# Rail to Rail Labs website

The public website for Rail to Rail Labs, built with Jekyll on GitHub Pages from CloudCannon's Hydra theme.

## Preview locally

Needs Ruby 3.2 or newer.

- **Ubuntu (24.04 or later):** `sudo apt install ruby-full build-essential zlib1g-dev`
- **Windows 11:** install the "with Devkit" build of Ruby from rubyinstaller.org.

Then, in this folder:

```
bundle config set --local path vendor/bundle
bundle install
bundle exec jekyll serve
```

Open http://localhost:4000; the site rebuilds when you save. The first command installs gems into `vendor/bundle` (ignored by git) instead of the system Ruby, so no `sudo` is needed.

## Add a page

Create a `.md` file in the top folder with this front matter:

```
---
title: About
---
```

`layout: page` is the default, so it is not needed.

Add the page to `_data/navigation.yml` to show it in the menu.

## Add a blog post

Create `_posts/YYYY-MM-DD-slug.md` with `title` and `categories` in its front matter. When the first post is published, add this to `_data/navigation.yml` to show the Blog menu link:

```
- name: Blog
  link: /blog/
```

## Add a product page

Copy `_products/_template.md` to `_products/<slug>.md`, fill in the front matter, and set `published: true`. The comments in the template explain each field. The product's card then appears automatically on the home page and on `/products/`. The template itself carries `published: false`, which is what keeps it off the site, so set it to `true` in your copy.

## Logos

The SVGs in `assets/images/` are copies of the brand kit's logos with the Barlow Condensed font embedded (base64), so they render inside an `<img>` without loading Google Fonts. Regenerate them from the brand kit; do not hand-edit them.

`rail-to-rail-labs-horizontal.svg` (track graphic on the left, "RAIL TO RAIL LABS" on one line) is a site-only variant derived from the badge for the header. It is not part of the brand kit. It uses the badge's graphic geometry and colors unchanged, with the same embedded font.

## Publish a legal text

1. Open `eula.md` or `privacy.md`.
2. Replace the placeholder body with the final reviewed Markdown.
3. Set `effective_date` and `last_updated` in the front matter.
4. Remove `placeholder: true`.

The EULA must match `installer/EULA.txt` in the add-on's source repo (a plain-text copy). Earlier versions stay in git history.

## Set up the support form

Edit `support.md`. A form embedded from another host would break the no-third-party rule, so link to the form instead.

## One-time GitHub setting

Settings, then Pages, then Build and deployment, then Source: "GitHub Actions".
