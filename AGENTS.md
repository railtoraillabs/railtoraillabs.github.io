# Agent guide

Read this first. The rules below come before everything else in this repository.

## What this repository is

The public website of Rail to Rail Labs, served by GitHub Pages. It is a Jekyll site built on CloudCannon's Hydra
theme and deployed by a GitHub Actions workflow. It hosts the legal and support pages that the Assembly Arborist
add-on links to: `/eula/`, `/privacy/` and `/support/`. Those URLs are built into shipped software, so they must never
move. If a page ever moves, leave a redirect page at the old path. The site also holds the company's product and blog
pages as they are added.

## The rules

1. **Secrets never pass through chat or the repo.** Never print, log or commit a key, token or password.
2. **The site sets no cookies and loads nothing from another host.** No analytics, third-party scripts, fonts, images,
   iframes or embeds. `scripts/check-no-third-party.rb` enforces this in CI. Never weaken it or add an exception to it.
3. **No prices or buy buttons.** Checkout stays on Freemius.
4. **Agents never write legal text.** The EULA and privacy policy are published by the owner only, after their own
   review. Never paste, draft, edit or reformat legal text, and never remove its placeholders.
5. **One branch per piece of work, from `main`, one pull request per branch.** Never commit or push to `main`, never
   force-push. The owner reviews and merges.
6. **Branding comes from the private `company-home` repo, and nothing else does.** Copy only the logo and palette from
   it. It is confidential: copy nothing else from it.
7. **Write files with your file tools.** Never use shell heredocs, `sed` or Python string escapes to write files: Windows
   paths and `\n` escapes get mangled on the way through a shell.

## Layout

Some of these paths may not exist yet. They are created as the site grows.

| Path | What it is |
|---|---|
| `_config.yml` | Jekyll and Hydra settings, site name and URL |
| `_data/navigation.yml`, `_data/footer.yml` | the menu and footer links |
| `_layouts/`, `_includes/` | page templates and reusable parts |
| `_sass/`, `css/screen.scss` | styles; `_sass/variables.scss` holds the palette, `_sass/fonts.scss` the self-hosted Barlow Condensed |
| `_posts/` | blog posts, `YYYY-MM-DD-slug.md` |
| `index.html`, `blog/index.html`, `products/index.html` | the home page and the blog and product listings |
| `_products/` | product pages; `_template.md` is the example to copy |
| `eula.md`, `privacy.md`, `support.md` | the legal and support pages (legal text is owner-only, rule 4) |
| `assets/` | logos, self-hosted fonts, favicon |
| `scripts/` | checks, such as `check-no-third-party.rb` |
| `.github/workflows/pages.yml` | builds every pull request and deploys `main` |
| `LICENSE-hydra` | the Hydra theme's license, kept with the theme's code |

## Build and test

Run from the repository root. Ruby with Bundler is required.

```
bundle install
bundle exec jekyll serve                       # preview at http://localhost:4000
bundle exec jekyll build
bundle exec ruby scripts/check-no-third-party.rb _site
bundle exec htmlproofer _site --disable-external --no-enforce-https
```

CI runs the same build and checks on every pull request, and deploys on push to `main`.

## Agent skills

### Issue tracker

GitHub Issues in `railtoraillabs/railtoraillabs.github.io`, used through the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` and `docs/adr/` at the repo root, created when first needed. See `docs/agents/domain.md`.
