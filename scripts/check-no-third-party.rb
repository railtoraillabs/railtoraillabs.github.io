#!/usr/bin/env ruby
# frozen_string_literal: true

# Fails (exit 1) if any built HTML, CSS, SVG or XML file loads a resource from
# a host other than the site itself. Plain <a href> links are allowed.
#
# Usage: ruby scripts/check-no-third-party.rb [_site]

require "nokogiri"
require "uri"

ALLOWED_HOSTS = ["railtoraillabs.github.io"].freeze
LINK_RELS = %w[stylesheet icon shortcut apple-touch-icon preload prefetch preconnect
               dns-prefetch manifest modulepreload].freeze
LOADING_ATTRS = %w[src srcset poster data].freeze
LOADING_TAGS = %w[iframe object embed script img source video audio track input image use].freeze
CSS_URL = /url\(\s*(?:"([^"]*)"|'([^']*)'|([^)\s]*))\s*\)/i
CSS_IMPORT = /@import\s+(?:url\(\s*)?(?:"([^"]*)"|'([^']*)')/i
HTML_EXT = %w[.html .htm].freeze
CSS_EXT = %w[.css].freeze
XML_EXT = %w[.svg .xml].freeze

root = ARGV[0] || "_site"
abort "No such directory: #{root}" unless File.directory?(root)

violations = []

def external?(url)
  u = url.to_s.strip
  return false if u.empty?
  return false unless u.start_with?("//") || u =~ %r{\Ahttps?://}i

  host = begin
    URI.parse(u.start_with?("//") ? "https:#{u}" : u).host
  rescue URI::InvalidURIError
    u[%r{\A(?:https?:)?//([^/?#:]+)}i, 1]
  end
  !ALLOWED_HOSTS.include?(host.to_s.downcase)
end

def css_urls(text)
  urls = text.scan(CSS_URL).map { |m| m.compact.first }
  urls += text.scan(CSS_IMPORT).map { |m| m.compact.first }
  urls
end

def srcset_urls(value)
  value.split(",").map { |part| part.strip.split(/\s+/).first }.compact
end

def check_css(text, file, where, violations)
  css_urls(text).each do |url|
    violations << [file, "#{where}: #{url}"] if external?(url)
  end
end

def check_doc(doc, file, violations)
  doc.traverse do |node|
    next unless node.element?

    name = node.name.downcase.sub(/\A.*:/, "")
    attrs = node.attributes.transform_keys { |k| k.downcase.sub(/\A.*:/, "") }

    if name == "link"
      rels = attrs["rel"]&.value.to_s.downcase.split
      if rels.intersect?(LINK_RELS)
        href = attrs["href"]&.value
        violations << [file, "<link rel=#{rels.join(' ')}> #{href}"] if external?(href)
      end
    end

    if LOADING_TAGS.include?(name)
      LOADING_ATTRS.each do |a|
        next unless attrs[a]

        urls = a == "srcset" ? srcset_urls(attrs[a].value) : [attrs[a].value]
        urls.each { |u| violations << [file, "<#{name} #{a}> #{u}"] if external?(u) }
      end
    end

    # xlink:href / href on SVG elements that load resources (<image>, <use>)
    if %w[image use].include?(name) && attrs["href"]
      u = attrs["href"].value
      violations << [file, "<#{name} href> #{u}"] if external?(u)
    end

    if attrs["style"]
      check_css(attrs["style"].value, file, "style attribute", violations)
    end

    if name == "style"
      check_css(node.text, file, "<style>", violations)
    end

    if name == "meta" && attrs["http-equiv"]&.value.to_s.downcase == "refresh"
      # Redirects are navigation, not loads; ignored.
    end
  end
end

files = Dir.glob(File.join(root, "**", "*")).select { |f| File.file?(f) }
files.each do |file|
  ext = File.extname(file).downcase
  rel = file
  begin
    if HTML_EXT.include?(ext)
      check_doc(Nokogiri::HTML(File.read(file, encoding: "UTF-8")), rel, violations)
    elsif CSS_EXT.include?(ext)
      check_css(File.read(file, encoding: "UTF-8"), rel, "css", violations)
    elsif XML_EXT.include?(ext)
      text = File.read(file, encoding: "UTF-8")
      check_doc(Nokogiri::XML(text), rel, violations)
      # SVG <style> blocks and CSS-in-attributes are covered by check_doc;
      # also scan the raw text for @import inside CDATA sections.
      check_css(text, rel, "raw", violations) if ext == ".svg"
    end
  rescue StandardError => e
    violations << [rel, "could not parse: #{e.message}"]
  end
end

violations.uniq!
if violations.empty?
  puts "OK: no third-party resource loads in #{files.size} files under #{root}"
  exit 0
end

warn "Third-party resource loads found:"
violations.each { |file, what| warn "  #{file}: #{what}" }
exit 1
