# jekyll-theme-flow <a href="https://gundestrup.github.io/flow/"><img align="right" src="https://gundestrup.github.io/flow/assets/badges/part-of-flow.svg?v=2" alt="Part of Flow software" height="40"></a>

[![Status: Active](https://img.shields.io/badge/status-active-success)](https://github.com/gundestrup/jekyll-theme-flow)
[![CI](https://github.com/gundestrup/jekyll-theme-flow/actions/workflows/ci.yml/badge.svg)](https://github.com/gundestrup/jekyll-theme-flow/actions/workflows/ci.yml)
[![Gem Version](https://img.shields.io/gem/v/jekyll-theme-flow)](https://rubygems.org/gems/jekyll-theme-flow)
[![Codecov](https://codecov.io/gh/gundestrup/jekyll-theme-flow/graph/badge.svg)](https://codecov.io/gh/gundestrup/jekyll-theme-flow)
[![Ruby](https://img.shields.io/badge/ruby-%E2%89%A5%203.3-red.svg)](https://www.ruby-lang.org/)
[![Jekyll](https://img.shields.io/badge/jekyll-4.x-blue.svg)](https://jekyllrb.com/)
[![License: AGPL v3](https://img.shields.io/badge/license-AGPL--3.0--or--later-blue.svg)](LICENSE.txt)
[<img src="https://devin.ai/assets/askdeepwiki.png" alt="Ask DeepWiki" height="20"/>](https://deepwiki.com/gundestrup/jekyll-theme-flow)
[![CodeFactor](https://www.codefactor.io/repository/github/gundestrup/jekyll-theme-flow/badge)](https://www.codefactor.io/repository/github/gundestrup/jekyll-theme-flow)
[![Semgrep](https://img.shields.io/badge/Semgrep-security-success)](https://github.com/gundestrup/jekyll-theme-flow)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=gundestrup_jekyll-theme-flow&metric=alert_status)](https://sonarcloud.io/dashboard?id=gundestrup_jekyll-theme-flow)

A Jekyll theme built on [Bulma](https://bulma.io) (CSS) and
[Alpine.js](https://alpinejs.dev) (interactivity), offering several
standard layout shells you can switch per site or per page.

No Node toolchain required — Bulma compiles through Jekyll's own Sass
pipeline, and Alpine is vendored into the theme.

<!-- markdownlint-disable MD033 -->
<picture>
  <source
    srcset="docs/assets/jekyll-theme-flow-demo.avif"
    type="image/avif">
  <source
    srcset="docs/assets/jekyll-theme-flow-demo.webp"
    type="image/webp">
  <img src="docs/assets/jekyll-theme-flow-demo.png"
       alt="jekyll-theme-flow demo">
</picture>
<picture>
  <source srcset="docs/assets/layout-demo.avif" type="image/avif">
  <source srcset="docs/assets/layout-demo.webp" type="image/webp">
  <img src="docs/assets/layout-demo.png" alt="jekyll-theme-flow layout shells">
</picture>
<!-- markdownlint-enable MD033 -->

## Installation

```ruby
# Gemfile
gem "jekyll-theme-flow"
```

```yaml
# _config.yml
theme: jekyll-theme-flow
```

`theme:` alone gives you layouts, includes, Sass and assets — Jekyll
also auto-requires the theme's runtime dependencies
(`jekyll-client-search`, `jekyll-icon-flow`, `jekyll-seo-tag`,
`jekyll-sitemap`), so the tags, search assets, SEO meta and
`sitemap.xml` work without listing them.

Every `flow.*`/`icon_flow.*`/`client_search.*` option has a sensible
default — the theme renders with zero config beyond `theme:`, and each
key can be overridden individually. When the theme is plugin-loaded it
also injects one config-level default that Liquid defaults can't reach:
`sass.quiet_deps: true`, which silences deprecation noise from the
vendored Bulma Sass while keeping warnings from *your* Sass visible
(set it explicitly to `false` to opt out).

To additionally enable the theme's own hooks (automatic sitemap/noindex
exclusion for archived pages, the `flow.sitemap` switch, and leaving out files
of features you don't use), load it as
a plugin too — either list it under `plugins:`:

```yaml
plugins:
  - jekyll-theme-flow
```

or move the gem into the `:jekyll_plugins` group in your Gemfile.

## Layouts

Set a site-wide default in `_config.yml`:

```yaml
flow:
  layout: sidebar-left   # sidebar-left | sidebar-right | topnav | portfolio | bare
```

Or per page via front matter:

```yaml
layout: default
flow_layout: topnav      # overrides the site default for this page
```

The `flow.lcars: true` skin option auto-selects `sidebar-left`
site-wide — see [README.LCARS.md](README.LCARS.md).

Named layouts (`sidebar-left`, `sidebar-right`, `topnav`, `portfolio`,
`bare`) also work directly in front matter.

| Shell | What you get |
| --- | --- |
| `sidebar-left` | Sticky left sidebar with expandable nav tree + content column (default) |
| `sidebar-right` | Same, sidebar on the right |
| `topnav` | Bulma navbar with hover dropdowns for children, no sidebar |
| `portfolio` | Fixed section menu, hero and a centred column, see [Portfolio](#portfolio-one-page-sites) |
| `bare` | Content only — no nav chrome |

The same demo front page rendered by each shell (real headless-Chrome
captures — `bundle exec rake docs:layouts` regenerates them):

<!-- markdownlint-disable MD033 -->
| `sidebar-left` | `sidebar-right` |
| --- | --- |
| <img src="docs/assets/layout-sidebar-left.png" alt="sidebar-left shell" width="560"> | <img src="docs/assets/layout-sidebar-right.png" alt="sidebar-right shell" width="560"> |
| `topnav` | `bare` |
| <img src="docs/assets/layout-topnav.png" alt="topnav shell" width="560"> | <img src="docs/assets/layout-bare.png" alt="bare shell" width="560"> |
<!-- markdownlint-enable MD033 -->

On mobile, sidebars collapse into a burger-toggled drawer (Alpine).

## Portfolio (one-page sites)

The `portfolio` shell is for personal or one-page sites: a fixed menu that
links to sections of the page, a hero, and a centred content column.

```yaml
lang: da                         # site default language
flow:
  layout: portfolio
  logo: /assets/logo.svg         # shown in the menu
  portfolio:
    hero:                        # false = no hero; flow_hero: false per page
      image: /assets/me.png
      image_alt: { da: "Portræt", en: "Portrait" }
      image_rounded: true        # false = square image
      title: Jane Doe            # optional
      subtitle: { da: "Læge", en: "Physician" }
      color: light               # any Bulma hero colour
    nav:
      da:
        - { title: "Om mig", url: "/#about" }
      en:
        - { title: "About me", url: "/en/#about" }
    languages:                   # optional language switch
      - { lang: da, label: Dansk, flag: "🇩🇰", url: "/" }
      - { lang: en, label: English, flag: "🇬🇧", url: "/en/" }
    social:
      - { title: GitHub, url: "https://github.com/me", icon: code }
      - { title: Papers, url: "https://example.com", icon_class: "si si-pubmed" }
```

- **Languages:** `nav` and the hero's `title`, `subtitle` and
  `image_alt` take one value, or one per language. The page's `lang:` selects
  it, and `lang:` in `_config.yml` is the fallback.
- **Language switch:** it links to the page with the same `ref:` front matter in
  the other language, or to that language's `url`. The link has the class
  `flow-lang-switch` and a `data-lang` attribute, so a site can store the
  visitor's choice.
- **Menu:** without `nav`, the shell shows the usual page menu instead. That
  menu has no language switch.
- **Social links:** `icon` uses the site's default icon pack, `icon_class` uses
  an icon font. With neither, the title is shown. `{% raw %}{% include portfolio/social.html %}{% endraw %}`
  repeats the links elsewhere, for example in `footer_custom.html`.
- **Own markup:** `hero_image_custom.html` replaces the hero image (for example
  with an image plugin's tag), and `hero_custom.html` adds to the hero.
- **Headings:** the hero title is the page's `<h1>` on `/` and on each
  language's `url`. Other pages keep their own `<h1>`.

## Navigation model

The nav tree is driven by front matter — same convention as
just-the-docs:

```yaml
title: Child Page
parent: Section      # title of the parent page
nav_order: 3         # optional ordering
nav_exclude: true    # optional: hide from nav
```

`grand_parent:` is honoured for auto-opening the tree on grandchildren.
The sidebar also detects URL-prefix ancestors, so the active branch opens
and every visible ancestor is marked `is-active` at any depth. The topnav
highlights the current page and its visible root/child ancestors.

Published **collection documents** from output-enabled collections
(except `posts`) join the nav tree with the same front matter —
`parent:` references a page *title*, `nav_order:` sorts,
`nav_exclude: true` hides. Category or collection index pages can
therefore sit next to regular pages, like JTD's collection support.
Non-output, unpublished, and future documents are omitted, as are posts:
dated entries aren't navigable pages.
Because `parent:` resolves by title rather than a stable ID, use unique
titles for navigation parents; duplicate titles can make the relationship
ambiguous.

An optional `icon:` front matter key renders an icon next to the title —
in the flat branch *and* the dropdown branch (resolved by the configured
default `icon_flow.pack`):

```yaml
title: Home
icon: home
```

## Search (jekyll-client-search)

The theme integrates
[jekyll-client-search](https://github.com/gundestrup/jekyll-client-search)
(a runtime dependency — it's pulled in automatically). Enable it:

```yaml
client_search:
  enabled: true
  engine: minisearch        # or elasticlunr / semantic
  collections: [posts]      # and/or include_pages: true
  dropdown:
    enabled: true
    redirect_url: /search/
```

The theme styles the fields and results of the `{% search_dropdown %}` and
`{% search_form %}` tags, also when you place them in your own templates.

Without any `client_search:` settings, a site that loads the theme as a plugin
gets no search files. Add `enabled: true` if you use the search tags yourself.

When enabled:

- **sidebar layouts** render a search bar in a top bar above the content
- **topnav** renders a smaller search field on the right of the navbar
- **bare** renders no search chrome
- the theme ships a **`search` layout** (`_layouts/search.html`) — add a
  page to your site to use it, since theme gems only ship
  `_layouts`/`_includes`/`_sass`/`assets`, not root pages:

  ```markdown
  ---
  layout: search
  title: Search
  permalink: /search/
  nav_exclude: true
  ---
  ```

All `client_search` options (fuzzy MiniSearch, Ollama embeddings, related
results, …) work as documented in the gem.

## Icons (jekyll-icon-flow)

Icons are provided by the
[jekyll-icon-flow](https://github.com/gundestrup/jekyll-icon-flow) gem
(a runtime dependency — pulled in automatically). Per-pack Liquid tags
emit normalized inline SVGs (`icon icon-<name>` classes, `currentColor`,
`1em` scaling):

```liquid
{% icon search %}                     → default pack (icon_flow.pack)
{% icon_lucide "file-text" size:1.5em class:"has-text-link" %}
{% icon_simple github %}              → brand icons
{% icon_custom logo %}                → your site's own SVGs
```

Theme chrome uses `{% icon_lucide %}` for its search icon and navigation
chevrons, so switching the site's default pack to a brand/custom pack cannot
silently remove those controls. Set `icon_flow.enabled: false` to hide all
icons. `{% include icon.html %}` remains a thin wrapper for site icons that
should follow `icon_flow.pack`.

```yaml
icon_flow:
  pack: lucide                     # lucide | simple | custom
  enabled: true                    # false = icon tags render nothing
  custom_dir: assets/icons/custom  # for icon_custom (e.g. svgrepo.com SVGs)
```

See the gem's README for the full styling contract and adapter model.

## Archiving pages

Superseded pages can stay live at their permalink under `/archive/`, get
a warning banner, and cross-link to their replacement — all driven by
one front matter key, `archive_link_current`.

**Archive a page** — set `layout: archive` and point it at the current
version:

```yaml
title: Section (2020)
layout: archive
permalink: /archive/section-2020.html   # convention: /archive/ + original path
archive_link_current: /section.html     # the page that replaced this one
nav_exclude: true
```

The `archive` layout renders a Bulma warning banner ("This is an
archived version" + link to the current page), then a "Versions of this
page" footer listing the current version and sibling archives. Archived
pages also get `<meta name="robots" content="noindex">` automatically —
`noindex: true` works standalone on any page (e.g. a search page).

**Cross-link from the current page** — add one line at the bottom of the
current version:

```liquid
{% include archive_versions.html %}
```

It renders a "Previous versions" footer listing every page whose
`archive_link_current` points back. Archiving a future version then
needs zero link maintenance.

**Archive index** — ship your own page using the `archive-index` layout:

```yaml
---
layout: archive-index
title: Archive
permalink: /archive/
nav_exclude: true
---
```

It lists every `layout: archive` page sorted by `archive_link_current`.

**Sitemap exclusion** — when the theme is also loaded as a plugin
(`plugins:` list or the `:jekyll_plugins` Gemfile group — see
Installation), `jekyll-sitemap` is pulled in automatically and archived
pages are excluded from `sitemap.xml` by a built-in hook. No config or
front matter needed beyond `layout: archive`. Both switches:

```yaml
flow:
  sitemap: false                  # drop the sitemap generator entirely
  archive:
    sitemap_exclude: false        # keep archived pages in sitemap.xml
```

If the theme is consumed via `theme:` only (no plugin load), the hook
can't run — the equivalent convention is scoped front-matter defaults:

```yaml
defaults:
  - scope:
      path: "archive"
    values:
      layout: archive
      sitemap: false       # excluded from sitemap.xml
      nav_exclude: true
```

Files under `archive/` then need only `title`, `permalink` and
`archive_link_current`. (Without the defaults, set `sitemap: false` in
each page's front matter.)

**Strings** — the theme has them in the languages under "Translating";
`flow.archive` replaces them:

```yaml
flow:
  archive:
    banner: "Dette er en arkiveret version."
    current_link: "Se den gældende version"
    versions_heading: "Versioner af denne side"
    previous_heading: "Tidligere versioner"
    current_label: "gældende"
    archived_label: "arkiveret"
    replaced_by: "erstattet af"
    index_empty: "Ingen arkiverede sider."
```

The demo site shows the convention: `archive/demo-2020.md` is archived
via the scoped defaults above, `demo-section.md` is its current version,
and `arkiv.md` uses `archive-index` at `/archive/`.

## Other config

```yaml
flow:
  layout: sidebar-left
  logo: /assets/logo.svg         # brand icon next to site.title (all pages)
  logo_enabled: true             # set false to hide without removing logo
  favicon: /assets/favicon.ico   # <link rel="icon">
  favicon_enabled: true          # set false to disable
  search_placeholder: "Search"   # placeholder text in the search field
  labels:                        # the theme's own texts, see "Translating"
    menu: "Menu"

  theme: auto                    # auto | light | dark — forces Bulma
                                 # data-theme; auto follows the OS
  lcars: false                   # true = LCARS skin — auto-selects the
                                 # sidebar-left shell + data-theme="dark"
                                 # see README.LCARS.md
  breadcrumbs: true              # "Parent > Child" above content
  children_toc: true             # auto child list at page bottom
  back_to_top: false             # floating back-to-top button
  last_edit: true                # "Page last modified" in footer when
                                 # page.last_modified(_at/_date) is set
  last_edit_format: "%-d %B %Y"  # strftime for the timestamp
  table_wrap: true               # wrap tables in .table-container

  footer_text: "Powered by ..."  # optional footer line
  footer_title: true             # false hides the site title in the footer
  footer_credit: true             # "This site uses Jekyll-Theme-Flow" link; false hides it
  heading_anchors: false          # JTD-style permalink icon on markdown headings with ids
  nav_cache: true                # precompute nav tree once per build
                                 # (plugin-loaded only); false = live
                                 # Liquid scans
  title_heading: false           # true = render page.title as <h1>
                                 # before content (opt-in)
  # archive:                     # banner/footer strings, see "Archiving pages"
  # post_lists:                  # teaser lists, see "Post lists"
```

## Translating the theme's texts

The short texts the theme adds itself, including those only read aloud by screen
readers, follow the page's `lang:`, then `lang:` in `_config.yml`. Arabic,
Chinese (simplified), Danish, English, French, German, Hindi and Spanish are
included; other languages show English until you add them.

Pages in Arabic, Hebrew, Persian and Urdu get `dir="rtl"` and a mirrored layout.
With the LCARS skin only the content is right-to-left, not the frame.

`flow.labels` changes the texts. Give one set, or one per language. Texts you
leave out keep the theme's translation:

```yaml
lang: da
flow:
  labels:
    da: { read_more: "Læs hele nyheden" }
    sv: { skip_link: "Hoppa till innehållet", read_more: "Läs mer" }
```

The keys are in [`_data/flow_texts/en.yml`](_data/flow_texts/en.yml).
`post_date` and `modified_date` are [strftime](https://www.strfti.me/) formats
where `%B` becomes the text `month_1` to `month_12`. `flow.last_edit_format`
still wins over `modified_date`.

Archive texts are set under `flow.archive`, and the search field's text also
under `flow.search_placeholder`.

### Help improve a translation

No native speaker has checked the Arabic, Chinese, French, German, Hindi and
Spanish texts yet. If something sounds wrong in your language, correct the file
in [`_data/flow_texts/`](_data/flow_texts) and open a pull request, or describe it in
an [issue](https://github.com/gundestrup/jekyll-theme-flow/issues).

## Post lists (featured / latest news)

`post_list.html` renders a configured teaser list — the Joomla
"featured articles"/"latest news" module analog. Define lists under
`flow.post_lists` and embed them anywhere:

```yaml
flow:
  post_lists:
    - id: featured
      heading: Featured          # optional
      source: featured           # "all" | "featured" | category path
      count: 2                   # max items
      columns: 2                 # 1 | 2 | 3 | 4 (Bulma column span)
      excerpt_chars: 200         # intro text length; 0 hides it
      thumbnail: true            # true | cover | false, see below
      more_url: /blog/           # optional footer link
      more_label: All posts
```

```liquid
{% include post_list.html id="featured" %}
```

Include params may also be passed directly (`{% include post_list.html
heading="Inline" source="all" count=1 columns=1 %}`) and override the
config entry of the same name. An unknown `id` renders nothing; omit `id`
for a list configured entirely by include params. `source: featured`
selects posts carrying
`featured: true` front matter, ordered by `featured_order` when present;
a category path selects posts directly in that category and in its
descendants (so `news` also covers `news/latest`).
Thumbnails come from `image:`/`thumbnail:` front matter first, then the
first rendered `<img>` in the post body (including Markdown images); its
`alt` is used when present. `thumbnail: true` (the default) shows the image
in its own proportions, at most 120 × 90 pixels. `thumbnail: cover` fills the
card width in a 4:3 box and crops what does not fit; use it for lists whose
images are large enough. `false` hides images.
Excerpts use `description:` when available, then the rendered post excerpt;
Markdown formatting is converted to plain text. Post titles are headings and
each "Read more" link has a title-specific accessible name. Nothing renders
for an empty selection.

The post-write PurgeCSS hook uses the pinned `purgecss@6.0.0` CLI and
honors Jekyll's configured destination (including `--destination`). It is
enabled by default only for production builds; set `purgecss.enabled: true`
to run it in development or `false` to disable it. CLI failures warn and
keep the unpurged CSS by default; set `purgecss.fail_on_error: true` to
fail the build instead. Set `purgecss.config` to use a site-specific config.
The shipped config reads the absolute destination from
`JEKYLL_THEME_FLOW_PURGECSS_DEST`; custom configs can use the same variable.
It purges compiled `assets/css/*.css` in place and leaves CSS elsewhere
(for example, vendored files under `assets/vendor/`) untouched.

`flow.title_heading: true` is for content that carries its title in
front matter instead of a markdown `#` heading (CMS/Joomla migrations).
Per page/layout: `title_heading: true` opts a single page in when the
site-wide switch is off, `title_heading: false` opts out. Layouts can
opt out the same way — `search`, `archive-index` and `blog` do, because
they render their own `<h1>`.

## Blog listing (jekyll-paginate-v3)

The theme ships a `blog` layout for
[jekyll-paginate-v3](https://github.com/ConvincibleMedia/jekyll-paginate-v3) —
add a page with pagination enabled:

```yaml
---
layout: blog
title: Blog
permalink: /blog/
pagination:
  enabled: true
---
```

It renders the paginator's `items` with Bulma cards and a numbered
`paginator.trail` navigation (`previous`/`next`/page links). With no
paginator — or a different pagination plugin — it falls back to listing
`site.posts`, so it degrades gracefully instead of breaking. The current
page number is rendered as a non-link with `aria-current="page"`.
Post titles use `<h2>` and excerpts are plain text so headings in a post
body don't disrupt the listing's heading hierarchy.

## Just-the-docs conventions

The theme understands the front matter and config a
[just-the-docs](https://just-the-docs.com) site already carries, so
migrating mostly means swapping `theme:` and the Gemfile line:

| JTD convention | Behaviour here |
| --- | --- |
| `layout: home` / `page` / `post` | Aliases of `default` — pages keep working unchanged |
| Non-post collections | Rendered collection documents join the nav tree — `parent:`/`nav_order:`/`nav_exclude:` work on docs like on pages |
| `parent:`, `nav_order:`, `nav_exclude:`, `grand_parent:` | Same nav semantics; `nav_order` pages sort first, then unordered pages by title |
| `child_nav_order: reversed` (or `desc`) | Reverses the parent's child listing |
| `has_children: false`, `has_toc: false` | Disables the auto "Table of contents" child list |
| `nav_enabled: false` | Renders the `bare` shell for that page |
| `nav_external_links` | Appended to the sidebar nav (`title`, `url`, `opens_in_new_tab`, `hide_icon`) |
| `aux_links` + `aux_links_new_tab` | Header/topbar links (`{name: url}` hash) |
| `breadcrumbs: false` | Per-page opt-out of breadcrumbs (`flow.breadcrumbs: false` site-wide) |
| `favicon_ico:` | Used as the favicon when `flow.favicon` is unset (`flow.favicon_enabled` still applies) |
| `footer_content:` | Rendered as escaped plain text; use `footer_custom.html` for trusted markup |
| JTD sidebar "This site uses Just the Docs" credit | Central footer renders "This site uses Jekyll-Theme-Flow" with a link to the repository (`flow.footer_credit: false` hides it) |
| `heading_anchors:` | Opt-in `flow.heading_anchors: true` adds the JTD-style permalink anchor icon to markdown headings that carry an id (`.no_anchor` skips a heading; headings without an id are unchanged) |
| `last_edit_timestamp:` / `last_edit_time_format:` | Aliases for `flow.last_edit` / `flow.last_edit_format`; `last_modified_date` front matter also feeds the timestamp |
| `search_placeholder_custom` include | Overrides the search field placeholder (`flow.search_placeholder` is the config alternative) |
| `{: .note}` `.new` `.important` `.warning` `.highlight` | Callout classes mapped onto Bulma colours |
| `{% raw %}{% seo %}{% endraw %}` | Emitted by `head.html` — `jekyll-seo-tag` is a runtime dependency, so meta tags work with zero config |

Site includes named `head_custom`, `header_custom`, `footer_custom`,
`nav_footer_custom`, `toc_heading_custom`, `hero_custom`,
`hero_image_custom` or
`search_placeholder_custom` are honoured at the equivalent spots
(theme ships them empty — your file wins, same as JTD).
`header_custom` renders inside the top bar next to the search slot;
`nav_footer_custom` renders at the bottom of the sidebar. The
`footer_content` config value is escaped as text; put trusted HTML in
`footer_custom.html` instead.

## Nav performance

When the theme is plugin-loaded, a built-in generator groups and sorts
the nav pages once per build (`site.data["flow_nav"]`). This removes the
old full `site.html_pages` scan for every nav node on every rendered
page. Liquid still traverses the menu tree to emit each page's navigation,
so the final rendering cost remains proportional to the nav output.
Consumers using `theme:` without the plugin keep working: the includes
fall back to live scans. Disable the generator with
`flow.nav_cache: false`.

## Customization surface

Intentionally small — the theme relies on Bulma components and helpers
(`menu`, `navbar`, `columns`, `is-hidden-*`, spacing helpers) rather
than bespoke CSS. The only custom CSS is the app shell plus small
component styles (`_sass/flow.scss`): fixed/sticky sidebar, drawer
positioning, chevron rotation, brand icon sizing, callouts.

Override the usual Jekyll way: same-named files in your site win
(`_includes/`, `_layouts/`, `_sass/`). Bulma Sass variables can be
re-themed via `@use "bulma" with (...)`.

Heavier visual skins are opt-in options layered on the same extension
points — `flow.lcars: true` enables the shipped LCARS skin, which
auto-selects the `sidebar-left` shell and a dark scheme (see
[README.LCARS.md](README.LCARS.md)). Sites can build their own skins
the same way via the hook includes, file overrides and site CSS. The
default UI stays the plain Bulma look.

## Development

```bash
bundle install
bundle exec rake ci        # RuboCop, audit, Semgrep, real-site tests and gem contents
bundle exec rake serve     # demo pages in repo root (_config.yml + _config_demo.yml)
```

The theme's Ruby code in `lib/` is exercised through real consumer-site Jekyll
builds; SimpleCov measures that coverage and CI uploads it to Codecov. The
badge reflects `lib/` coverage — templates and vendored assets are not
instrumented. SonarCloud analyses the repository automatically;
the scanner excludes vendored Bulma and Alpine. Consumer-site tests assert
rendered HTML and accessibility attributes, while the Jekyll build compiles
Sass. Alpine behavior (active-trail expansion, `x-cloak` removal, burger
drawer, sidebar toggles) is regression-tested end to end: the suite builds
a fixture site, serves it via WEBrick, and inspects the live DOM in headless
Chrome (`test/theme_alpine_test.rb`, skipped when no Chrome/Chromium binary
is present — `CHROME_PATH` overrides the search).
The search dropdown JavaScript is owned by `jekyll-client-search` and
linted/tested in that gem; this theme does not currently run a dedicated HTML
validator or CSS linter.
Use `bundle exec rake "version:bump[patch]"` to bump `version.rb` and the lockfile,
add a dated changelog entry, and run `bundle exec rake version:pre_release`
before tagging. GitHub `release` environment and RubyGems trusted publishing
must be configured before publishing.

Known upstream noise: Bulma 1.0.x emits a handful of Sass `if()`
deprecation warnings during build — harmless, fixed upstream eventually.

## Inspiration

The nav model borrows the `parent`/`nav_order` convention from
[just-the-docs](https://just-the-docs.com), and the feature set was
extracted from real sites built on bulma-clean-theme-style overrides.

The `portfolio` shell is inspired by
[jamigibbs/phantom](https://github.com/jamigibbs/phantom), on our Bulma + Alpine base.

## License

Copyright (C) 2026 Svend Gundestrup.
AGPL-3.0-or-later — see [LICENSE.txt](LICENSE.txt).
