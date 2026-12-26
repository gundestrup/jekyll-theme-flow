# Changelog

<!-- markdownlint-configure-file { "MD024": { "siblings_only": true } } -->

## [Unreleased]

## [0.11.1] - 2026-12-26

### Fixed

- **The closed side menu no longer covers the page from 769 to 1023 px.** In the
  `sidebar-left` and `sidebar-right` shells, with or without the LCARS skin, it is now
  hidden at every width where the menu button shows.
- **The menu button opens the side menu.** The click that opened the menu also counted
  as a click outside it and closed it again.

## [0.11.0] - 2026-12-26

### Added

- **The theme's own texts in Arabic, Simplified Chinese and Hindi.** Set `lang` to
  `ar`, `zh` or `hi`. `flow.labels` and `flow.archive` still win.
- **Right-to-left pages.** Pages in Arabic, Hebrew, Persian and Urdu get `dir="rtl"`
  and a mirrored layout. With the LCARS skin only the content is right-to-left.

### Changed

- Sites and pages with `lang` set to `ar`, `zh` or `hi` get translated texts instead of
  the site language's or English ones.

## [0.10.0] - 2026-12-25

### Added

- **The theme's own texts in Spanish, German and French**, with month names and
  date formats. `flow.labels` and `flow.archive` still win.

### Changed

- Sites and pages with `lang` set to `es`, `de` or `fr` get these texts instead of
  the site language's or English ones.

## [0.9.0] - 2026-12-25

### Added

- **The theme's own texts in Danish**, including archive pages, default page
  titles and the texts for screen readers. They follow the page's `lang`, then
  the site's. `flow.labels` and `flow.archive` still win.
- Month names in post dates and "Page last modified" follow the language. The
  formats are the texts `post_date` and `modified_date` in `flow.labels`.

### Changed

- **Sites and pages with `lang: da` get Danish texts instead of English ones.**
- A page in a language the theme includes no longer gets the site's own
  `flow.labels` in another language; it gets the theme's texts.

## [0.8.0] - 2026-12-24

### Added

- The `{% search_dropdown %}` and `{% search_form %}` tags of
  jekyll-client-search are styled: the results box, the search page's field and
  button, and the layout in an opened navbar menu. Long result titles are cut
  off with an ellipsis.

### Fixed

- PurgeCSS no longer removes the highlight of the result selected with the
  arrow keys, or the Bulma styles of results on the search page. Rules for
  `data-source` in your own CSS under `assets/css/` are kept too.

## [0.7.0] - 2026-12-24

### Added

- `portfolio` shell for one-page sites: a fixed menu with section links, a hero
  with image, title, subtitle and social links, and a centred content column.
  Select it with `flow.layout: portfolio`, `flow_layout: portfolio` or
  `layout: portfolio`, and configure it under `flow.portfolio`. The menu and
  hero texts can differ per language, with an optional language switch.
- `hero_custom` and `hero_image_custom` includes for your own hero markup.
- `flow.labels` translates the theme's own texts, such as "Skip to main content",
  "Menu", "Read more" and the screen reader labels, per language if needed.
- `flow.footer_title: false` hides the site title in the footer.

### Changed

- Files of unused features are no longer written to the site when the theme is
  loaded as a plugin: the LCARS CSS and font without `flow.lcars`, and the
  search index and scripts without any `client_search:` settings. If you use the
  search tags without such settings, set `client_search.enabled: true`.

### Fixed

- A long site title wraps on phones instead of pushing the menu button off the
  screen.
- The phone menu in the topnav shell closes when you tap a link, also one to a
  section of the same page.

## [0.6.0] - 2026-12-24

### Added

- Post lists: `thumbnail: cover` shows the image across the full card width,
  cropped to 4:3.

### Changed

- Post lists show images as thumbnails, at most 120 × 90 pixels and in their own
  proportions. They used to fill the card width in a 4:3 box, which enlarged and
  distorted small images. Set `thumbnail: cover` for large images.

## [0.5.6] - 2026-12-22

### Changed

- Faster builds on sites with large collections: the child-page list, the LCARS
  top bar and the LCARS sidebar searched every page and document from every post
  and hidden page. They now search only when the navigation tree has no answer
  and, for the child-page list, some page names this one as its `parent`.

### Fixed

- LCARS top bar and sidebar: a page below a section's URL (a photo under
  `/gallery/`, say) had no active section, and the sidebar showed only the
  page itself. Pages without a `parent` now resolve their section by URL.
- LCARS sidebar geometry: the base sidebar's content-driven sizing
  (`min-width: min(18rem, 85vw)` from 0.5.3) won over the skin's fixed
  `width: 9.5rem`, stretching the column to 18rem while the shell still
  reserved a 9.5rem gutter — the column overlapped the content and the
  search bar. The skin now resets `min-width`/`max-width`.
- LCARS sidebar chevrons: the sidebar nav was missing the `flow-nav`
  class, so toggle buttons rendered as full-width rows under each bar
  and nested links lost their depth indentation. They now sit as small
  black notches in the 2rem channel beside the element.
- LCARS sidebar polish: the pinned column's `height: auto` lets
  `top`/`bottom` size it (the base `height: 100vh` pushed the last 8rem
  below the fold), the hairline right border is dropped (the black
  channel separates the column), and nested links sit on the black
  column instead of Bulma's dark/selected menu-item fills.

## [0.5.5] - 2026-12-21

### Fixed

- Jekyll emptied `.jekyll-cache` on every build of a site using the theme: the
  `sass.quiet_deps` default was added to `site.config` after the site was
  created, so Jekyll's two configuration checks always disagreed. The default
  now comes from the theme's `_config.yml`, which ships in the gem and is merged
  before the site exists (a site's own `sass:` keys still win).

### Changed

- The demo site's settings moved from `_config.yml` to `_config_demo.yml`
  (not shipped); `rake serve` / `rake demo_build` use both files. `_config.yml`
  now holds only theme defaults. Sites that load the theme from a local path
  used to inherit the demo's `client_search` and `icon_flow` settings; set
  `client_search.include_pages` and `icon_flow.pack` in the site if you relied
  on them.

## [0.5.4] - 2026-12-21

### Fixed

- Sidebar expander caret sits at the right end of the row and uses Bulma's
  menu item color at every nesting level, switching to the selected/inverted
  color on active rows (including hover/focus). Bulma's `.menu-list button`
  width/display overrides had pushed the overlaid icon to the start of the
  label.
- Breadcrumb separator and active item are readable and on one line: the
  separator uses `--bulma-text-weak`, the active item uses
  `--bulma-text-strong`, and the `.content li + li` margin is reset so
  breadcrumb items share the same baseline.

## [0.5.3] - 2026-12-21

### Fixed

- Sidebar width scales to its content (`width: max-content`, min 18rem,
  capped at 32rem / 85vw) instead of wrapping or clipping long/nested menu
  items in a fixed 18rem column.

## [0.5.2] - 2026-12-21

### Fixed

- Nested sidebar menu depth is now computed from each include's own
  `depth` parameter instead of the shared Liquid `nav_depth` variable, which
  nested includes overwrote and which over-indented later sibling branches.

## [0.5.1] - 2026-12-21

### Fixed

- Sidebar menu highlights are full-width for every item: the expander button
  is overlaid instead of shrinking the parent link, and Bulma's menu CSS
  variables (`--bulma-menu-nested-list-margin`/`-padding-left`,
  `--bulma-menu-list-border-left`) plus depth-based link padding replace the
  inset nested list box, so top-level, parent and nested rows share the same
  highlight width.

## [0.5.0] - 2026-12-21

### Added

- Optional heading anchor links (`flow.heading_anchors: true`, default off;
  JTD `heading_anchors` parity): markdown headings that already carry an
  id get the standard permalink anchor icon (`.anchor-heading`, hidden
  until hover/focus, `aria-labelledby` pointing at the heading; `.no_anchor`
  skips a heading and headings without an id are left unchanged). Ships the
  MIT-licensed allejo `jekyll-anchor-headings` Liquid include as
  `_includes/anchor_headings.html` and renders through the theme's `icon_lucide`
  + Bulma `.icon` styling. Off by default because the Liquid pass costs build
  time on large sites.
- Central footer credit: the default footer renders "This site uses
  Jekyll-Theme-Flow" with a link to the GitHub repository (just-the-docs
  parity, in the central footer instead of the sidebar). Opt out with
  `flow.footer_credit: false`.

## [0.4.0] - 2026-12-06

### Added

- `flow.title_heading` (site-wide) / `title_heading:` (per page or nested
  layout front matter) renders `page.title` as `<h1 class="title">`
  between breadcrumbs and content in all four shells — for content that
  carries its title in front matter rather than a markdown heading
  (CMS/Joomla migrations). Layout-level values reach the include via
  `layout.*`, which Jekyll accumulates inner→outer while rendering the
  layout chain; `archive-index`, `search` and `blog` opt out this way
  because they render their own `<h1>`.
- `layout: blog` — paginated post listing for jekyll-paginate-v3 using
  the native payload (`paginator.items`, `paginator.trail` with
  `num`/`page`/`current`, `paginator.previous|next` index
  references); uses heading-level-two post titles and text-only excerpts,
  and falls back to a plain `site.posts` list when no paginator is present.
- Published documents from output-enabled non-post collections join the
  nav tree like just-the-docs collections: `NavGenerator` scans
  `site.pages` plus publishable `collection.docs`; the Liquid fallback
  scans `site.html_pages` plus output-enabled collection docs.
  Category/collection index pages can carry
  `parent:`/`nav_order:`/`nav_exclude:`.
- `_includes/post_list.html` + `flow.post_lists` site config — a
  configurable teaser-card list (Joomla "featured articles"/"latest
  news" module analog). Each entry takes `id`, `heading`, `source`
  (`all`|`featured`|category path; `featured` selects posts with
  `featured: true` front matter), `count`, `columns` (1–4 Bulma
  spans), `excerpt_chars`, `thumbnail`, `more_url`/`more_label`.
  Embedded via `{% include post_list.html id="..." %}`; inline include
  params override the config entry. Thumbnails prefer `image:`/
  `thumbnail:` front matter, then the first `<img>` in the post body.
- `flow.lcars` — optional LCARS skin, a single switch: enabling it
  auto-selects the `sidebar-left` shell site-wide (an explicit
  `flow.layout` is overridden with a plugin warning; per-page
  `flow_layout:` still wins) and implies `data-theme="dark"` when
  `flow.theme` is unset or `auto`. Ships the vendored `lcars.css`
  component library (MIT, bare-element rules stripped), a
  `lcars-skin.css` layer (Okuda palette as `--lcars-*` props, dark-scheme
  Bulma variable overrides, chrome and component styling) and the
  Antonio display face. `lcars_header.html` emits the elbow/bar/title
  chrome plus the top-level nav element row with an active-section
  decorator cap; `sidebar_lcars.html` renders the current section's
  subtree with per-section `--lcars-nav` colors. Chrome and the sidebar
  column are pinned with `position: fixed` and the chrome is opaque —
  no scrolled-content bleed-through (Bulma's `overflow-x` on `html`
  breaks `position: sticky`, hence fixed + a reserved shell gutter).
  `flow.theme: light` opts out completely. See README.LCARS.md.
- `ThemeFlow::PurgeCSS` post-write hook + shipped `purgecss.config.js`
  — strips unused Bulma selectors from the built stylesheet when a
  pinned `purgecss@6.0.0` binary is available; paths follow Jekyll's
  configured destination, and `purgecss.enabled`/`fail_on_error` gates it.

### Changed

- Dev-tooling bumps: `rubocop` 1.92.2 → 1.92.3 (plus transitive
  `parser` 3.3.14.0, `prism` 2.1.0, `rubocop-ast` 1.53.0, and
  `regexp_parser` 2.13.4), then `rubocop` 1.92.3 → 1.93.0 and
  `rubocop-ast` 1.53.0 → 1.54.0.
- Integration dependency bump: `jekyll-client-search` 0.5.1 → 0.5.2.
- Development Ruby pin bumped to 3.4.13 (CVE-2026-132825); `ruby/setup-ruby` bumped to v1.343.0.

### Fixed

- PurgeCSS now gets the actual Jekyll destination instead of assuming
  `_site`; its CLI version is pinned for repeatable builds. The shipped
  config only processes `assets/css/*.css` so CSS in other directories
  is not copied to unrelated paths.
- `post_list.html` now scopes multi-segment category sources to the full
  category path, preserves excerpt text as escaped text, and uses
  contextual links/heading semantics for cards. Featured lists honor
  migrated `featured_order` values, then show unranked featured posts.
  Descriptions take priority over body excerpts, which are converted from
  Markdown before rendering as text — the trailing escape was dropped
  because `markdownify` already encodes entities (`&` previously showed
  as literal `&amp;`). Unknown list IDs render nothing rather than
  unexpectedly falling back to all posts.
- `blog` now gives each "Read more" link an article-specific accessible
  label.

- `NavGenerator#nav_pages` scanned `site.documents`, which merges
  `collection.files` — `Jekyll::StaticFile` responds to neither
  `collection` nor `output_ext`, so any static file inside a collection
  directory crashed the build. Now iterates `collection.docs` per
  non-post collection.
- A node whose `parent:` equals a same-titled ancestor's title (e.g. a
  subcategory named like its parent category) previously expanded itself
  until `MAX_DEPTH`; `node_for` now rejects the node from its own
  children. The Liquid fallbacks got the equivalent guard
  (`k.url != p.url`), which also keeps `nav_tree` from recursing
  forever for direct self-links; `nav_tree` also enforces the same
  maximum depth as the Ruby generator to stop longer parent cycles.
- `NavGenerator` now uses Jekyll's HTML extension set when selecting pages
  and collection docs, preserving `.htm`/`.xhtml` pages as well as `.html`.
- The Liquid fallbacks excluded posts with
  `p.collection.label != 'posts'`, but `DocumentDrop#collection` already
  returns the label string — `.label` on it is `nil`, so the filter was
  inert and posts leaked into the nav pool (every post became a navbar
  root for `theme:`-only consumers or `flow.nav_cache: false`). They now
  build their pool from output-enabled non-post collections and honor
  Jekyll's `published`/future rules; collection static files are not
  considered as pages.
- The current page in `blog` pagination used an anchor without `href`;
  it now renders as a non-link `<span>` with `aria-current="page"`.
- `blog` used Liquid's `default` filter for `paginator.items`; an empty
  array was treated as missing and replaced with all `site.posts`.
  It now falls back only when the paginator items payload is `nil`.
- A rendered blog excerpt could contain its own `<h1>`, creating a
  second top-level heading inside a listing. Blog card titles are `<h2>`
  and excerpts are text-only now.
- `nav_tree` auto-opened ancestors only via `page.parent`/
  `page.grand_parent` front matter, so on pages nested deeper than two
  levels the active item stayed buried inside collapsed groups. Ancestor
  detection now uses URL-prefix matching (`page.url` starts-with
  `p.url`, `/` excluded), which marks and opens the trail at any depth
  and works for posts whose ancestors are category URLs.
- `NavGenerator#node_for` attached children by `parent:` title under
  *every* same-titled node, so a subtree rendered once per matching
  parent (e.g. a subcategory named like its section duplicated the
  section's children). A claimed set now lets the first node in tree
  order own each child; same-title cycles also terminate earlier.

## [0.3.2] - 2026-11-10

### Added

- Gemspec `description` (previously missing) — an RDoc `==`-headed blurb
  so rubygems.org renders it as markup — plus `metadata` URIs
  (`homepage_uri`, `source_code_uri`, `changelog_uri`, `bug_tracker_uri`,
  `allowed_push_host`, `rubygems_mfa_required`).

## [0.3.1] - 2026-11-08

### Fixed

- SonarCloud quality gate: add `lang`/`title` to `docs/assets/demo.html`
  and a `//NOSONAR` marker on `_includes/head.html` — `<title>` is
  emitted by `{% seo %}`, which the web analyzer cannot expand.

## [0.3.0] - 2026-11-08

### Added

- `rake docs:demo` — captures the checked-in illustrative overview as
  animated AVIF + WebP + static PNG (headless Chrome + ffmpeg + img2webp;
  build-host tools), embedded in README via `<picture>`. Examples are
  schematic, not generated from a live Jekyll build; the sequence opens
  with a wireframe strip of the four layout shells.
- `rake docs:layouts` — real per-shell screenshots (sidebar-left,
  sidebar-right, topnav, bare) captured from live demo builds with
  headless Chrome, embedded as a gallery in the README Layouts section;
  the stills are also encoded into an animated
  `layout-demo.{avif,webp,png}` cycling the four shells.
- just-the-docs migration parity (all documented in README):
  - `layout: home`, `page` and `post` aliases of `default`; `{% seo %}`
    meta tags via the new `jekyll-seo-tag` runtime dependency; callout
    classes `.note .new .important .warning .highlight` in theme CSS.
  - `NavGenerator` precomputes the nav tree into
    `site.data["flow_nav"]` once per build (`theme:`-only consumers
    keep the Liquid fallback; `flow.nav_cache: false` opts out), with
    JTD ordering — `nav_order` first, then natural title sort — and
    `child_nav_order: reversed|desc|descending` on parents.
  - Breadcrumbs above content (`flow.breadcrumbs` site-wide,
    `breadcrumbs: false` per page) and an auto children TOC
    (`flow.children_toc`, `has_children: false`, `has_toc: false`).
  - `aux_links` + `aux_links_new_tab` in the topnav navbar-end and the
    sidebar top bar; `nav_external_links` appended to the sidebar nav
    (`title`/`url`/`opens_in_new_tab`/`hide_icon`).
  - `flow.back_to_top` floating button, `flow.theme: light|dark`
    `data-theme` attribute, `nav_enabled: false` → `bare` shell,
    `favicon_ico:` fallback, `table_wrap` `.table-container` wrapping
    and a skip-to-main link.
  - Footer "Page last modified" from `last_modified_at` /
    `last_modified` / `last_modified_date` front matter, controlled by
    `flow.last_edit` / `flow.last_edit_format` plus the JTD aliases
    `last_edit_timestamp` / `last_edit_time_format`.
  - Empty include override hooks: `head_custom`, `header_custom`,
    `footer_custom`, `nav_footer_custom`, `search_placeholder_custom`
    and `toc_heading_custom` — site files win, matching the JTD
    convention.

### Changed

- The no-JS search form `action` now follows
  `client_search.dropdown.redirect_url` instead of hardcoding
  `/search/`.
- In-range gem updates: `addressable` 2.9.1 → 2.9.2, `minitest`
  6.0.6 → 6.1.0, `sass-embedded` 1.107.1 → 1.108.1;
  `BUNDLED WITH` 4.0.21 → 4.0.24.
- CI: `ruby/setup-ruby` pin bumped v1.335.0 → v1.338.0.

### Fixed

- Escape `footer_content` before rendering so config text cannot inject
  HTML; use the trusted `footer_custom.html` include for markup.
- Apply `relative_url` to `nav_external_links` so local links respect
  the site's `baseurl` while absolute external URLs remain unchanged.
- Give navbar burger buttons a visible "Menu" label and preserve their
  four decorative bars for Bulma's burger styling.
- Mark the live-search input as a combobox and expose the results popup
  as a named listbox while keeping its result list compatible with
  jekyll-client-search.

## [0.2.0] - 2026-10-31

### Fixed

- Archived posts and collection documents are now excluded from
  `sitemap.xml` and get `noindex` too — the archive hook moved from
  `:pages, :post_init` to a `:site, :post_read` sweep over
  `site.pages + site.documents` (document `:post_init` fires before
  front matter is merged, so `layout: archive` was invisible there).
- Demo `_config.yml` now excludes `jekyll-theme-flow.gemspec` from
  `_site` — a stale generated copy made Bundler resolve the path gem
  from `_site/` instead of the repo root.

### Changed

- Test suite migrated from RSpec to Minitest (`spec/` → `test/`,
  jekyll-test-harness `framework: :minitest`); coverage, codecov and
  sonar wiring updated accordingly.
- CI matrix now includes a non-blocking Ruby 4.0 leg alongside
  3.3/3.4; `.ruby-version` remains 3.4.12.
- Dependency updates: jekyll-client-search 0.4.0,
  jekyll-icon-flow 0.1.2, rubocop 1.92.2, sass-embedded 1.107.1,
  plus transitive bumps; development dep `rspec` replaced by
  `minitest ~> 6.0`.
- README gained an Inspiration section (just-the-docs nav model;
  planned `layout: portfolio` one-pager after jamigibbs/phantom).
- Version now lives in `lib/jekyll/theme_flow/version.rb`
  (`Jekyll::ThemeFlow::VERSION`), matching the sibling-plugin
  convention; `version:bump` rewrites the constant.
- Updated vendored Bulma Sass conditional syntax to avoid deprecation
  warnings with current Sass.
- Constrained runtime plugin dependencies to compatible version series,
  avoiding open-ended gemspec warnings.
- CI: Semgrep moved from inline `pip3 install semgrep==1.176.0` pins in `ci.yml` and `release.yml` to hashed `.github/requirements-ci.txt` (compiled from `requirements-ci.in`, Python 3.12), installed with `--require-hashes`. Bumped Semgrep to 1.180.0. Added `.github/dependabot.yml` covering github-actions, bundler, and the new `/.github` pip requirements.

## [0.1.1] - 2026-10-06

### Fixed

- `LICENSE.txt` now contains the verbatim AGPL-3.0 text (was a stub);
  added the missing README license section.

### Added

- SimpleCov coverage instrumentation matching the fleet pattern:
  `lib/**/*.rb` tracked, Cobertura formatter and a 90% floor on CI,
  skippable via `COVERAGE=false`. Current suite covers 100% of the
  theme's Ruby lib (13/13 lines).

## [0.1.0] - 2026-10-04

- Bulma and Alpine.js theme with sidebar-left, sidebar-right, topnav and bare layouts.
- Navigation, search and icon integration with jekyll-client-search and jekyll-icon-flow.
- Real Jekyll consumer-site integration tests and Ruby 3.3/3.4 CI.
- Escape site and page metadata, keep theme controls on Lucide, and provide a search form fallback.
- Archive support: `archive` and `archive-index` layouts, `archive_versions` include,
  automatic `noindex` for archived/`noindex: true` pages, and a documented
  scoped-defaults convention for sitemap exclusion.
- Navigation: `is-active` on the current item and its direct parent in the sidebar
  tree and topnav dropdown; optional `icon:` front matter rendered in both branches.
- Theme lib (`lib/jekyll-theme-flow.rb`): bundling `jekyll-sitemap` as a runtime
  dependency (auto-loaded with the theme), a `flow.sitemap` disable switch, and a
  hook that excludes archived pages from sitemap.xml when the theme is plugin-loaded.
- Config defaults injection: plugin-loaded consumers get `sass.quiet_deps: true`
  (silences vendored Bulma deprecation warnings) unless they set it themselves.
