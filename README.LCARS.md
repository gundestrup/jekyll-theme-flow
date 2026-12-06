# LCARS skin (`flow.lcars`)

![LCARS skin — elbow and golden bar header, colored element top nav,
sidebar element column](docs/assets/LCARS.png)

The theme ships an optional LCARS-style skin: a dark, Okuda-inspired
frame built on a vendored copy of
[joernweissenborn/lcars](https://github.com/joernweissenborn/lcars) (MIT).
It is **off by default** — the stock UI stays the plain Bulma look — and
turns on with one line of config:

```yaml
# _config.yml
flow:
  lcars: true
```

That's the whole setup: enabling the option auto-selects the
`sidebar-left` shell and `data-theme="dark"`, and the chrome markup,
the stylesheets and the Antonio display font all ship inside the gem.

## What you get

- **Fixed header chrome**: `lcars-elbow` + `lcars-bar` + `lcars-title`
  (the site title) with a decorated right-end cap — the canonical
  "buttons under the bar" frame. The chrome is pinned and fully opaque —
  scrolling content never shows through the gaps.
- **Pinned sidebar**: the element column stays fixed under the chrome on
  desktop (the gutter is reserved on the shell); below desktop it keeps
  the theme's off-canvas drawer behavior, hung under the frame.
- **Top nav row**: the nav roots render as colored `lcars-element`s;
  the section the current page belongs to wears a golden
  `lcars-element-decorator` cap and `aria-current`.
- **Sidebar element column**: instead of the usual tree, the sidebar
  shows the *current section's* subtree — the section link followed by
  its children — colored by a per-section `--lcars-nav` value from a
  six-color rotation.
- **Skin layer**: canonical palette as `--lcars-*` custom properties,
  dark-scheme Bulma variable overrides (black background, pastel text),
  Antonio on titles/nav/buttons/headings, the `h1` bar motif, pill
  buttons/tags/pagination, palette-edged cards, the footer stripe, and
  styled form/search controls.
- **Dark-only**: every skin selector is scoped
  `html[data-theme="dark"]`; enabling the option emits
  `data-theme="dark"` so the skin always activates.

## How it works

The skin is implemented entirely with the theme's own extension points,
so it stays maintainable and overridable:

| Piece | Shipped file | Notes |
| --- | --- | --- |
| Vendored LCARS components | `assets/css/lcars.css` | `lcars/css/lcars.css` (MIT), bare-element rules stripped so they don't fight Bulma |
| Skin layer | `assets/css/lcars-skin.css` | palette + `data-theme="dark"` scoped rules on Bulma/theme classes |
| Display font | `assets/fonts/antonio-400-700.woff2` | preloaded in `<head>` when the skin is on |
| Header chrome | `_includes/lcars_header.html` | emitted at the top of the `sidebar-left` shell |
| Sidebar | `_includes/sidebar_lcars.html` | `sidebar.html` delegates to it when enabled |
| Enable logic | `_includes/lcars_enabled.html` | resolves `flow_lcars_on` + `flow_data_theme` |

`head.html` links both stylesheets and the font preload only when the
skin is active; `default.html` emits `data-theme` from the same gate.

### Nav model

The standard nav model drives both LCARS menus — nothing new to learn:

- `nav_order:` sorts the top element row, `nav_exclude:` hides entries.
- `parent:` (a *title*) builds the hierarchy; the sidebar shows the
  section the current page belongs to. Posts resolve their section via
  their first category, matching the category index page's title.
- Duplicate titles stay ambiguous — keep parent titles unique.

## Configuration reference

```yaml
flow:
  lcars: true            # the whole setup — see below
  theme: dark            # optional — see below
  nav_cache: true        # recommended — see below
```

- **`flow.layout`** — nothing to set: the skin only exists for the
  `sidebar-left` shell, so `lcars: true` selects it automatically,
  overriding an explicit `flow.layout` (the plugin logs a warning when
  it does). A per-page or per-layout `flow_layout:` still wins for that
  page — the escape hatch for a chromeless page inside an LCARS site —
  and such pages get no chrome, no skin stylesheets and no `data-theme`
  change.
- **`flow.theme`** — `light` opts the skin out completely (no chrome, no
  stylesheets, `data-theme="light"`, and `flow.layout` is left alone).
  `dark` or unset/`auto` activates it; in every active case
  `data-theme="dark"` is emitted.
- **`flow.nav_cache`** — keep it on (the default). The sidebar subtree
  reads `site.data.flow_nav`; without it the sidebar intentionally shows
  only the current page (live parent scans can recurse on self-parented
  titles). The header element row keeps its own Liquid fallback and
  still renders.
- **Plugin vs `theme:`** — the Liquid fallbacks cover `theme:`-only
  consumers for the header; the sidebar's degraded mode applies there
  too.

## Customizing the skin

Same-named files win, so sites can override any piece:

- `_includes/lcars_header.html` / `_includes/sidebar_lcars.html` —
  replace the chrome or sidebar markup.
- Site CSS after the skin links (e.g. via `head_custom.html`) — override
  `--lcars-*` palette values or any rule; the active-section decorator
  stays golden by convention.
- The body font is deliberately **not** skinned — it stays the site's
  own (the demo screenshot uses Montserrat, loaded by the site).

## Provenance

- `assets/css/lcars.css` — vendored copy of
  `lcars/css/lcars.css` from joernweissenborn/lcars, MIT license, with
  bare-element rules (`html`/`body`/`h1-h6`/`a:*`, bare `input`/`table`)
  removed so they don't fight Bulma.
- `assets/fonts/antonio-400-700.woff2` — Antonio (OFL), the closest
  freely-distributable match to the LCARS/Okuda display face.
- Palette values are the canonical Okuda hexes from the vendored
  library; the reference consumer implementation (gundestrup.dk)
  documents its design sources in `SOURCES.md`.
