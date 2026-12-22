# frozen_string_literal: true

require "test_helper"

# Parity features for sites migrating from just-the-docs-style
# conventions: layout aliases, empty include override hooks, {% seo %},
# breadcrumbs, auto children TOCs, nav ordering, aux/external links,
# callouts and the small chrome switches. All asserted against real
# build output.
class ThemeParityTest < Minitest::Test
  def files
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "home", "title" => "Home", "nav_order" => 1)
        contents "Welcome"
      end
      file "plain.md" do
        frontmatter("layout" => "page", "title" => "Plain")
        contents "Plain page"
      end
      file "section.md" do
        frontmatter("layout" => "default", "title" => "Section", "nav_order" => 2)
        contents "Section page"
      end
      file "child.md" do
        frontmatter("layout" => "default", "title" => "Child", "parent" => "Section")
        contents "Child page"
      end
      file "grandchild.md" do
        frontmatter("layout" => "default", "title" => "Grandchild", "parent" => "Child")
        contents "Grandchild page"
      end
      file "deep-root.md" do
        frontmatter("layout" => "default", "title" => "DeepRoot",
                    "nav_order" => 7, "permalink" => "/deep/")
        contents "Deep root"
      end
      file "deep-child.md" do
        frontmatter("layout" => "default", "title" => "DeepChild",
                    "parent" => "DeepRoot", "permalink" => "/deep/child/")
        contents "Deep child"
      end
      file "deep-grandchild.md" do
        frontmatter("layout" => "default", "title" => "DeepGrandchild",
                    "parent" => "DeepChild", "permalink" => "/deep/child/grandchild/")
        contents "Deep grandchild"
      end
      file "deep-leaf.md" do
        frontmatter("layout" => "default", "title" => "DeepLeaf",
                    "parent" => "DeepGrandchild",
                    "permalink" => "/deep/child/grandchild/leaf/")
        contents "Deep leaf"
      end
      file "deep-topnav.md" do
        frontmatter("layout" => "default", "title" => "DeepTopnav",
                    "parent" => "DeepGrandchild", "flow_layout" => "topnav",
                    "nav_exclude" => true,
                    "permalink" => "/deep/child/grandchild/topnav/")
        contents "Deep topnav"
      end
      file "_posts/2025-12-31-deep-post.md" do
        frontmatter("layout" => "post", "title" => "DeepPost",
                    "categories" => %w[deep child grandchild],
                    "permalink" => "/deep/child/grandchild/2025/12/31/deep-post/")
        contents "Deep post"
      end
      file "sorter.md" do
        frontmatter("layout" => "default", "title" => "SortSection", "nav_order" => 3)
        contents "Sort parent"
      end
      file "zebra.md" do
        frontmatter("layout" => "default", "title" => "Zebra", "parent" => "SortSection")
        contents "z"
      end
      file "alpha.md" do
        frontmatter("layout" => "default", "title" => "Alpha", "parent" => "SortSection")
        contents "a"
      end
      file "ordered.md" do
        frontmatter("layout" => "default", "title" => "Ordered",
                    "parent" => "SortSection", "nav_order" => 1)
        contents "o"
      end
      file "revparent.md" do
        frontmatter("layout" => "default", "title" => "Reversed",
                    "child_nav_order" => "reversed", "nav_order" => 4)
        contents "Reversed parent"
      end
      file "rev-a.md" do
        frontmatter("layout" => "default", "title" => "RevA", "parent" => "Reversed")
        contents "a"
      end
      file "rev-z.md" do
        frontmatter("layout" => "default", "title" => "RevZ", "parent" => "Reversed")
        contents "z"
      end
      file "no-toc.md" do
        frontmatter("layout" => "default", "title" => "NoTOC",
                    "has_toc" => false, "nav_exclude" => true)
        contents "No toc here"
      end
      file "no-toc-child.md" do
        frontmatter("layout" => "default", "title" => "NoTOCChild",
                    "parent" => "NoTOC", "nav_exclude" => true)
        contents "child"
      end
      file "hidden.md" do
        frontmatter("layout" => "default", "title" => "Hidden",
                    "nav_enabled" => false, "nav_exclude" => true)
        contents "No chrome"
      end
      file "dated.md" do
        frontmatter("layout" => "default", "title" => "Dated",
                    "last_modified" => "2026-01-02", "nav_exclude" => true)
        contents "Old"
      end
      file "dated2.md" do
        frontmatter("layout" => "default", "title" => "Dated2",
                    "last_modified_date" => "2026-03-04", "nav_exclude" => true)
        contents "Older"
      end
      file "blog.md" do
        frontmatter("layout" => "post", "title" => "Blog", "nav_exclude" => true)
        contents "Post page"
      end
      file "descparent.md" do
        frontmatter("layout" => "default", "title" => "DescParent",
                    "child_nav_order" => "descending", "nav_order" => 5)
        contents "Descending parent"
      end
      file "desc-a.md" do
        frontmatter("layout" => "default", "title" => "DescA", "parent" => "DescParent")
        contents "a"
      end
      file "desc-z.md" do
        frontmatter("layout" => "default", "title" => "DescZ", "parent" => "DescParent")
        contents "z"
      end
      file "unsafe-parent.md" do
        frontmatter("layout" => "default", "title" => '<img src=x onerror="alert(1)">',
                    "nav_exclude" => true)
        contents "unsafe parent"
      end
      file "unsafe-child.md" do
        frontmatter("layout" => "default", "title" => "SafeChild",
                    "parent" => '<img src=x onerror="alert(1)">', "nav_exclude" => true)
        contents "safe child"
      end
      file "_includes/header_custom.html" do
        contents '<span class="x-header-marker">H</span>'
      end
      file "_includes/toc_heading_custom.html" do
        contents '<h2 class="title is-6">Custom contents</h2>'
      end
      file "_includes/search_placeholder_custom.html" do
        contents "Søg i arkivet"
      end
      file "top.md" do
        frontmatter("layout" => "topnav", "title" => "TopNav", "nav_order" => 6)
        contents "Topnav page"
      end
      file "_includes/head_custom.html" do
        contents '<meta name="x-head-marker" content="1">'
      end
      file "_includes/nav_footer_custom.html" do
        contents '<span class="x-nav-footer">site credit</span>'
      end
      file "_includes/footer_custom.html" do
        contents '<span class="x-footer">extra footer</span>'
      end
    end
  end

  def config
    {
      "title" => "Parity Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => { "layout" => "sidebar-left" },
      "client_search" => {
        "enabled" => true,
        "engine" => "minisearch",
        "include_pages" => true,
        "dropdown" => { "enabled" => true, "redirect_url" => "/soeg/" }
      },
      "aux_links" => { "Source" => "https://example.com/src" },
      "aux_links_new_tab" => true,
      "nav_external_links" => [
        { "title" => "Club", "url" => "https://example.com/club", "opens_in_new_tab" => true }
      ],
      "favicon_ico" => "/icons/parity.ico",
      "footer_content" => "Built with tests",
      "last_edit_timestamp" => true,
      "last_edit_time_format" => "%Y"
    }
  end

  def page(site, url)
    site.pages.find { |p| p.url == url }.output
  end

  def nav_section(html)
    start = html.index('aria-label="site navigation"')
    finish = html.index('id="main-content"')

    assert start && finish, "nav/main markers missing from page"
    html[start...finish]
  end

  # Files exercising nav participation for collection documents: a `docs`
  # collection with parent/child docs, a same-titled child (parent equal
  # to its own title — the self-expansion hazard), a static file inside
  # the collection dir (site.documents merges collection.files) and one
  # post that must never reach the nav.
  def collection_files
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home", "nav_order" => 1)
        contents "Welcome"
      end
      file "_docs/guide.md" do
        frontmatter("layout" => "default", "title" => "Guide", "nav_order" => 2)
        contents "Guide body"
      end
      file "_docs/guide/install.md" do
        frontmatter("layout" => "default", "title" => "Install", "parent" => "Guide")
        contents "Install body"
      end
      file "_docs/draft.md" do
        frontmatter("layout" => "default", "title" => "DraftDoc",
                    "parent" => "Guide", "published" => false)
        contents "Draft body"
      end
      file "_docs/future.md" do
        frontmatter("layout" => "default", "title" => "FutureDoc",
                    "parent" => "Guide", "date" => "2999-01-01 00:00:00 +0000")
        contents "Future body"
      end
      file "_docs/dup-root.md" do
        frontmatter("layout" => "default", "title" => "DupSection", "nav_order" => 3)
        contents "dup root"
      end
      file "_docs/dup-child.md" do
        frontmatter("layout" => "default", "title" => "DupSection", "parent" => "DupSection")
        contents "dup child"
      end
      file "_docs/dup-descendant.md" do
        frontmatter("layout" => "default", "title" => "DupDescendant",
                    "parent" => "DupSection")
        contents "shared descendant"
      end
      file "_docs/logo.txt" do
        contents "a static file inside a collection dir"
      end
      file "_hidden/private.md" do
        frontmatter("layout" => "default", "title" => "PrivateDoc", "nav_order" => 4)
        contents "This collection is not output"
      end
      file "cycle-root.md" do
        frontmatter("layout" => "default", "title" => "CycleRoot", "nav_order" => 5)
        contents "cycle root"
      end
      file "cycle-child.md" do
        frontmatter("layout" => "default", "title" => "CycleChild", "parent" => "CycleRoot")
        contents "cycle child"
      end
      file "cycle-back.md" do
        frontmatter("layout" => "default", "title" => "CycleRoot", "parent" => "CycleChild")
        contents "cycle back"
      end
      file "navbar.md" do
        frontmatter("layout" => "default", "title" => "NavbarTest",
                    "flow_layout" => "topnav", "nav_exclude" => true)
        contents "navbar test"
      end
      file "xhtml-page.xhtml" do
        frontmatter("layout" => "default", "title" => "XHTMLPage", "nav_order" => 6)
        contents "XHTML page"
      end
      file "_posts/2026-01-01-news.md" do
        frontmatter("layout" => "post", "title" => "NewsPost")
        contents "news"
      end
      file "noheading.md" do
        frontmatter("layout" => "default", "title" => "NoHeading",
                    "title_heading" => false, "nav_exclude" => true)
        contents "no heading"
      end
      file "archive-idx.md" do
        frontmatter("layout" => "archive-index", "title" => "ArchiveIdx",
                    "nav_exclude" => true)
        contents ""
      end
      file "search-page.md" do
        frontmatter("layout" => "search", "title" => "SearchResults",
                    "nav_exclude" => true)
        contents ""
      end
      file "heading-opt-in.md" do
        frontmatter("layout" => "default", "title" => "HeadingOptIn",
                    "title_heading" => true, "nav_exclude" => true)
        contents "heading opt-in"
      end
      file "heading-bare.md" do
        frontmatter("layout" => "default", "title" => "HeadingBare",
                    "flow_layout" => "bare", "nav_exclude" => true)
        contents "bare heading"
      end
      file "heading-right.md" do
        frontmatter("layout" => "default", "title" => "HeadingRight",
                    "flow_layout" => "sidebar-right", "nav_exclude" => true)
        contents "right heading"
      end
      file "heading-topnav.md" do
        frontmatter("layout" => "default", "title" => "HeadingTopnav",
                    "flow_layout" => "topnav", "nav_exclude" => true)
        contents "topnav heading"
      end
    end
  end

  def collection_config
    config.merge(
      "collections" => {
        "docs" => { "output" => true },
        "hidden" => { "output" => false }
      }
    )
  end

  def doc(site, url)
    site.collections["docs"].docs.find { |d| d.url == url }.output
  end

  def test_home_and_page_layout_aliases_render_the_docs_shell
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/"), "flow-sidebar"
      assert_includes page(site, "/plain.html"), "flow-sidebar"
    end
  end

  def test_navbar_burgers_have_visible_names_and_four_decorative_lines
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")
      top = page(site, "/top.html")

      assert_includes home, 'id="mobile-only-menu-label"'
      assert_includes home, 'class="flow-navbar-menu-label">Menu</span>'
      assert_includes top, '<span id="topnav-menu-label" class="flow-navbar-menu-label">Menu</span>'

      start = home.index('class="navbar-burger"')
      finish = home.index("</button>", start)
      assert start && finish, "mobile navbar burger missing"
      burger = home[start...finish]

      assert_includes burger, 'aria-labelledby="mobile-only-menu-label"'
      assert_equal 4, burger.scan('<span aria-hidden="true"></span>').size
      refute_includes burger, "is-sr-only"
    end
  end

  def test_search_dropdown_uses_combobox_and_listbox_semantics
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, 'role="combobox"'
      assert_includes home, 'aria-autocomplete="list"'
      assert_includes home, 'aria-haspopup="listbox"'
      assert_includes home, 'aria-controls="flow-search-results-full"'
      assert_includes home, '<div id="flow-search-results-full" class="flow-search-results"'
      assert_includes home, 'role="listbox" aria-label="Search suggestions"'
      assert_includes home, '<ul class="flow-search-results-items" role="presentation"'
      assert_includes home, 'aria-hidden="true" data-cs-dropdown-results></ul>'

      css = File.read(File.join(site.dest, "assets/css/theme.css"))
      assert_includes css, ".client-search-dropdown-item"
      assert_includes css, ".client-search-dropdown-link"
    end
  end

  def test_emits_seo_tag_metadata_without_site_side_config
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, "<title>Home | Parity Site</title>"
      assert_includes home, 'property="og:'
      assert_includes home, 'rel="canonical"'
      assert_includes home, "application/ld+json"
    end
  end

  def test_empty_include_hooks_pick_up_site_overrides
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, 'name="x-head-marker"'
      assert_includes home, "x-nav-footer"
      assert_includes home, "x-footer"
    end
  end

  def test_renders_breadcrumb_chain_from_parent_front_matter
    jekyll_build(config: config, files: files) do |site|
      grandchild = page(site, "/grandchild.html")

      assert_includes grandchild, 'class="breadcrumb'
      start = grandchild.index('class="breadcrumb')
      finish = grandchild.index("</nav>", start)
      assert finish, "breadcrumb nav not closed"
      crumbs = grandchild[start...finish]
      assert_includes crumbs, 'href="/section.html"'
      assert_includes crumbs, 'href="/child.html"'
      assert_includes crumbs, 'aria-current="page">Grandchild'

      refute_includes page(site, "/"), 'class="breadcrumb'
    end
  end

  def test_children_toc_lists_child_pages_and_has_toc_disables_it
    jekyll_build(config: config, files: files) do |site|
      section = page(site, "/section.html")

      assert_includes section, "flow-children-toc"
      # Heading text is covered by the toc_heading_custom override test.
      assert_includes section, 'href="/child.html"'

      # Child is itself a parent (of Grandchild) — its TOC lists it.
      child_toc = page(site, "/child.html")[/flow-children-toc.*/m]
      assert_includes child_toc, 'href="/grandchild.html"'

      refute_includes page(site, "/alpha.html"), "flow-children-toc"
      refute_includes page(site, "/no-toc.html"), "flow-children-toc"
    end
  end

  def test_nav_orders_nav_order_pages_before_title_sorted_pages
    jekyll_build(config: config, files: files) do |site|
      nav = nav_section(page(site, "/sorter.html"))

      assert_operator nav.index('href="/ordered.html"'), :<, nav.index('href="/alpha.html"')
      assert_operator nav.index('href="/alpha.html"'), :<, nav.index('href="/zebra.html"')
    end
  end

  def test_child_nav_order_reversed_flips_child_listing
    jekyll_build(config: config, files: files) do |site|
      toc = page(site, "/revparent.html")[/flow-children-toc.*/m]

      assert_operator toc.index('href="/rev-z.html"'), :<, toc.index('href="/rev-a.html"')
    end
  end

  def test_nav_enabled_false_renders_the_bare_shell
    jekyll_build(config: config, files: files) do |site|
      hidden = page(site, "/hidden.html")

      refute_includes hidden, "flow-sidebar"
      refute_includes hidden, "navbar"
    end
  end

  def test_nav_external_links_render_at_the_bottom_of_the_sidebar_nav
    jekyll_build(config: config, files: files) do |site|
      nav = nav_section(page(site, "/"))

      assert_includes nav, 'href="https://example.com/club"'
      assert_includes nav, 'target="_blank"'
      assert_includes nav, "external-link"
    end
  end

  def test_nav_external_local_links_respect_baseurl_and_absolute_urls_do_not
    settings = config.merge(
      "baseurl" => "/docs",
      "nav_external_links" => [
        { "title" => "Club", "url" => "https://example.com/club" },
        { "title" => "Guide", "url" => "/guide.html" }
      ]
    )
    jekyll_build(config: settings, files: files) do |site|
      nav = nav_section(page(site, "/"))

      assert_includes nav, 'href="https://example.com/club"'
      assert_includes nav, 'href="/docs/guide.html"'
    end
  end

  def test_aux_links_render_in_the_top_bar_with_new_tab
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, "flow-aux-links"
      assert_includes home, 'href="https://example.com/src"'
      assert_includes home, 'target="_blank"'
    end
  end

  def test_back_to_top_is_opt_in
    jekyll_build(config: config, files: files) do |site|
      refute_includes page(site, "/"), "back-to-top"
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "back_to_top" => true })
    jekyll_build(config: settings, files: files) do |site|
      assert_includes page(site, "/"), "back-to-top"
      assert_includes page(site, "/"), 'aria-label="Back to top"'
    end
  end

  def test_last_modified_shows_in_footer_and_last_edit_disables_it
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/dated.html"), "Page last modified:"
      refute_includes page(site, "/"), "Page last modified:"
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "last_edit" => false })
    jekyll_build(config: settings, files: files) do |site|
      refute_includes page(site, "/dated.html"), "Page last modified:"
    end
  end

  def test_flow_theme_forces_a_bulma_color_scheme
    jekyll_build(config: config, files: files) do |site|
      refute_includes page(site, "/"), "data-theme"
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "theme" => "dark" })
    jekyll_build(config: settings, files: files) do |site|
      assert_includes page(site, "/"), 'data-theme="dark"'
    end
  end

  def test_search_form_action_follows_dropdown_redirect_url
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/"), 'action="/soeg/"'
    end
  end

  def test_renders_skip_link_main_content_id_and_table_wrap
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, 'class="skip-to-main" href="#main-content"'
      assert_includes home, 'id="main-content"'
      assert_includes home, "table-container"
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "table_wrap" => false })
    jekyll_build(config: settings, files: files) do |site|
      refute_includes page(site, "/"), "table-container"
    end
  end

  def test_callout_aliases_ship_in_theme_css
    jekyll_build(config: config, files: files) do |site|
      css = File.read(File.join(site.dest, "assets/css/theme.css"))

      %w[.note .new .important .warning .highlight].each do |klass|
        assert_includes css, klass
      end
    end
  end

  def test_header_custom_renders_inside_the_top_bar
    jekyll_build(config: config, files: files) do |site|
      home = page(site, "/")

      assert_includes home, "x-header-marker"
      assert_operator home.index("flow-topbar"), :<, home.index("x-header-marker")
      assert_operator home.index("x-header-marker"), :<, home.index('id="main-content"')
    end
  end

  def test_toc_heading_custom_overrides_the_heading
    jekyll_build(config: config, files: files) do |site|
      section = page(site, "/section.html")

      assert_includes section, "Custom contents"
      refute_includes section, "Table of contents"
    end
  end

  def test_default_toc_heading_without_site_override
    plain_files = jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents "Welcome"
      end
      file "section.md" do
        frontmatter("layout" => "default", "title" => "Section")
        contents "Section page"
      end
      file "child.md" do
        frontmatter("layout" => "default", "title" => "Child", "parent" => "Section")
        contents "Child page"
      end
    end
    jekyll_build(config: config, files: plain_files) do |site|
      assert_includes page(site, "/section.html"), "Table of contents"
    end
  end

  def test_heading_anchors_opt_in_adds_jtd_permalinks
    heading_files = jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents <<~MD
          # Welcome

          ## First section

          ## Skipped {: .no_anchor }

          <h2>No id heading</h2>
        MD
      end
    end

    jekyll_build(config: config, files: heading_files) do |site|
      refute_includes page(site, "/"), "anchor-heading"
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "heading_anchors" => true })
    jekyll_build(config: settings, files: heading_files) do |site|
      html = page(site, "/")

      assert_includes html, 'class="anchor-heading"'
      assert_includes html, 'href="#welcome"'
      assert_includes html, 'href="#first-section"'
      assert_includes html, 'aria-labelledby="welcome"'
      refute_includes html, 'href="#skipped"'
      refute_includes html, 'href="#no-id-heading"'
    end
  end

  def test_post_layout_alias_renders_the_docs_shell
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/blog.html"), "flow-sidebar"
    end
  end

  def test_child_nav_order_descending_flips_child_listing
    jekyll_build(config: config, files: files) do |site|
      toc = page(site, "/descparent.html")[/flow-children-toc.*/m]

      assert toc, "children toc missing"
      assert_operator toc.index('href="/desc-z.html"'), :<, toc.index('href="/desc-a.html"')
    end
  end

  # Posts are not in the nav tree, so their children come from a search of the
  # site, which runs only for titles some page names as its parent.
  def test_children_toc_finds_children_of_pages_outside_the_nav_tree
    extra = files.merge(jekyll_files do
      file "_posts/2026-01-02-trip.md" do
        frontmatter("layout" => "default", "title" => "Trip")
        contents "Trip"
      end
      file "_posts/2026-01-03-alone.md" do
        frontmatter("layout" => "default", "title" => "Alone")
        contents "Alone"
      end
      file "trip-notes.md" do
        frontmatter("layout" => "default", "title" => "Trip notes", "parent" => "Trip")
        contents "Notes"
      end
    end)

    jekyll_build(config: config, files: extra) do |site|
      assert site.data["flow_nav"]["parents"]["Trip"]
      trip, alone = %w[Trip Alone].map do |title|
        site.posts.find do |post|
          post.title == title
        end.output
      end

      assert_includes trip[/flow-children-toc.*/m], "/trip-notes.html"
      refute_includes alone, "flow-children-toc"
    end
  end

  def test_site_wide_switches_disable_breadcrumbs_and_children_toc
    settings = config.merge("flow" => { "layout" => "sidebar-left",
                                        "breadcrumbs" => false, "children_toc" => false })
    jekyll_build(config: settings, files: files) do |site|
      refute_includes page(site, "/grandchild.html"), 'class="breadcrumb'
      refute_includes page(site, "/section.html"), "flow-children-toc"
    end
  end

  def test_aux_links_render_in_topnav_navbar_end
    jekyll_build(config: config, files: files) do |site|
      # navbar-end only exists in the topnav shell — sidebar pages put
      # aux links in the top bar instead.
      top = page(site, "/top.html")

      assert_includes top, "navbar-end"
      navbar_end = top[top.index("navbar-end")..]
      assert_includes navbar_end, 'href="https://example.com/src"'
    end
  end

  def test_last_modified_date_jtd_format_and_timestamp_keys
    jekyll_build(config: config, files: files) do |site|
      # last_edit_time_format "%Y" applies to both source keys
      assert_includes page(site, "/dated.html"), "Page last modified: 2026"
      assert_includes page(site, "/dated2.html"), "Page last modified: 2026"
    end

    settings = config.merge("last_edit_timestamp" => false)
    jekyll_build(config: settings, files: files) do |site|
      refute_includes page(site, "/dated.html"), "Page last modified:"
    end
  end

  def test_favicon_ico_fallback_and_flow_favicon_precedence
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/"), 'rel="icon" href="/icons/parity.ico"'
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left",
                                        "favicon" => "/flow/wins.ico" })
    jekyll_build(config: settings, files: files) do |site|
      assert_includes page(site, "/"), 'rel="icon" href="/flow/wins.ico"'
    end
  end

  def test_footer_credits_the_theme_with_a_link_to_the_repository
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "This site uses"
      assert_includes html,
                      '<a href="https://github.com/gundestrup/jekyll-theme-flow">Jekyll-Theme-Flow</a>'
    end

    settings = config.merge("flow" => { "layout" => "sidebar-left", "footer_credit" => false })
    jekyll_build(config: settings, files: files) do |site|
      refute_includes page(site, "/"), "This site uses"
    end
  end

  def test_footer_content_config_renders_in_footer
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/"), "Built with tests"
    end
  end

  def test_footer_text_and_content_are_escaped_and_markup_uses_footer_custom_hook
    settings = config.merge(
      "flow" => { "layout" => "sidebar-left", "footer_text" => "<strong>plain text</strong>" },
      "footer_content" => '<script>alert("unsafe")</script>'
    )
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "&lt;strong&gt;plain text&lt;/strong&gt;"
      refute_includes html, "<strong>plain text</strong>"
      assert_includes html, "&lt;script&gt;alert(&quot;unsafe&quot;)&lt;/script&gt;"
      refute_includes html, '<script>alert("unsafe")</script>'
      assert_includes html, '<span class="x-footer">extra footer</span>'
    end
  end

  def test_search_placeholder_custom_overrides_the_placeholder
    jekyll_build(config: config, files: files) do |site|
      assert_includes page(site, "/"), 'placeholder="Søg i arkivet"'
    end
  end

  def test_precomputes_flow_nav_tree_and_index_when_plugin_loaded
    jekyll_build(config: config, files: files) do |site|
      nav = site.data["flow_nav"]

      assert nav, "flow_nav missing — generator did not run"
      assert_equal "Home", nav["roots"].first["title"]

      section = nav["index"]["Section"]
      assert_equal "/section.html", section["url"]
      assert_equal "/child.html", section["children"].first["url"]
      assert_equal "/grandchild.html", section["children"].first["children"].first["url"]

      sort_children = nav["index"]["SortSection"]["children"].map { |n| n["url"] }
      assert_equal ["/ordered.html", "/alpha.html", "/zebra.html"], sort_children

      rev_children = nav["index"]["Reversed"]["children"].map { |n| n["url"] }
      assert_equal ["/rev-z.html", "/rev-a.html"], rev_children

      desc_children = nav["index"]["DescParent"]["children"].map { |n| n["url"] }
      assert_equal ["/desc-z.html", "/desc-a.html"], desc_children
    end
  end

  # flow.nav_cache: false exercises the same Liquid fallback a
  # `theme:`-only consumer gets (the plugin never loads, flow_nav is
  # never populated).
  def test_nav_and_breadcrumbs_fall_back_with_nav_cache_disabled
    settings = config.merge("flow" => { "layout" => "sidebar-left", "nav_cache" => false })
    jekyll_build(config: settings, files: files) do |site|
      assert_nil site.data["flow_nav"]

      nav = nav_section(page(site, "/sorter.html"))
      assert_operator nav.index('href="/ordered.html"'), :<, nav.index('href="/alpha.html"')
      assert_operator nav.index('href="/alpha.html"'), :<, nav.index('href="/zebra.html"')

      grandchild = page(site, "/grandchild.html")
      assert_includes grandchild, 'class="breadcrumb'
      assert_includes page(site, "/section.html"), "flow-children-toc"
    end
  end

  def test_deep_active_navigation_trail_and_current_page_semantics
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/deep/child/grandchild/leaf/")

      assert_includes html, 'href="/deep/" class="is-active"'
      assert_includes html, 'href="/deep/child/" class="is-active"'
      assert_includes html, 'href="/deep/child/grandchild/" class="is-active"'
      current_link = 'href="/deep/child/grandchild/leaf/" ' \
                     'class="is-active" aria-current="page"'
      assert_includes html, current_link
      assert_operator html.scan('x-data="{ open: true }"').size, :>=, 3
    end
  end

  def test_topnav_highlights_visible_ancestors_of_a_deep_page
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/deep/child/grandchild/topnav/")

      assert_includes html, '<a class="navbar-link is-active" href="/deep/"'
      assert_includes html, '<a class="navbar-item is-active" href="/deep/child/"'
    end
  end

  def test_deep_active_navigation_trail_for_posts_with_or_without_nav_cache
    [true, false].each do |nav_cache|
      settings = config.merge(
        "flow" => { "layout" => "sidebar-left", "nav_cache" => nav_cache }
      )
      jekyll_build(config: settings, files: files) do |site|
        post = site.posts.find { |candidate| candidate.url.end_with?("/deep-post/") }
        refute_nil post
        html = post.output

        assert_includes html, 'href="/deep/" class="is-active"'
        assert_includes html, 'href="/deep/child/" class="is-active"'
        assert_includes html, 'href="/deep/child/grandchild/" class="is-active"'
      end
    end
  end

  def test_escapes_unsafe_aux_external_and_breadcrumb_titles
    settings = config.merge(
      "aux_links" => { '<img src=x onerror="alert(1)">' => "https://example.com/x" },
      "nav_external_links" => [
        { "title" => '<b onmouseover="alert(1)">', "url" => "https://example.com/club" }
      ]
    )
    jekyll_build(config: settings, files: files) do |site|
      home = page(site, "/")

      assert_includes home, "&lt;img src=x onerror=&quot;alert(1)&quot;&gt;"
      assert_includes home, "&lt;b onmouseover=&quot;alert(1)&quot;&gt;"
      refute_includes home, 'onerror="alert(1)"><'
      refute_includes home, '<b onmouseover="alert(1)">'

      child = page(site, "/unsafe-child.html")
      start = child.index('class="breadcrumb')
      finish = child.index("</nav>", start)
      assert start && finish
      crumbs = child[start...finish]
      assert_includes crumbs, "&lt;img src=x onerror=&quot;alert(1)&quot;&gt;"
      refute_includes crumbs, '<img src=x onerror="alert(1)">'
    end
  end

  # Collection documents join the nav tree (JTD collections parity);
  # posts never do. A static file inside a collection dir must not
  # crash nav_pages — site.documents merges collection.files, and
  # Jekyll::StaticFile has no `collection`/`output_ext`.
  def test_collection_documents_join_nav_and_posts_stay_out
    jekyll_build(config: collection_config, files: collection_files) do |site|
      nav = site.data["flow_nav"]
      titles = nav["roots"].map { |n| n["title"] }

      assert_equal %w[Home Guide DupSection CycleRoot XHTMLPage], titles
      %w[NewsPost DraftDoc FutureDoc PrivateDoc].each { |title| refute_includes titles, title }

      guide = nav["index"]["Guide"]
      assert_equal "/docs/guide/install.html", guide["children"].first["url"]
      assert_equal 1, guide["children"].size

      assert File.exist?(File.join(site.dest, "docs", "logo.txt"))
    end
  end

  def test_nav_generator_honors_jekyll_publish_settings
    settings = collection_config.merge("future" => true, "unpublished" => true)
    jekyll_build(config: settings, files: collection_files) do |site|
      children = site.data["flow_nav"]["index"]["Guide"]["children"]
      child_titles = children.map { |node| node["title"] }

      assert_includes child_titles, "DraftDoc"
      assert_includes child_titles, "FutureDoc"
      refute_includes site.data["flow_nav"]["roots"].map { |node| node["title"] }, "PrivateDoc"
    end
  end

  # A doc whose parent carries the same title (subcategory named like its
  # category) must not keep expanding itself until MAX_DEPTH.
  def test_same_title_child_does_not_recurse_into_itself
    jekyll_build(config: collection_config, files: collection_files) do |site|
      dup = site.data["flow_nav"]["index"]["DupSection"]

      # The root owns children shared by same-titled parents. This
      # prevents duplicate subtrees and keeps same-title cycles finite.
      dup_children = dup["children"]
      descendant_count = dup_children.count { |node| node["title"] == "DupDescendant" }
      assert_equal 1, descendant_count
      same_title_child = dup_children.find { |node| node["title"] == "DupSection" }
      refute_nil same_title_child
      assert_empty same_title_child["children"]
    end
  end

  # The Liquid fallback path (theme:-only consumers / nav_cache: false)
  # must filter posts the same way — `p.collection` already IS the
  # collection label string — and keep same-title children finite via
  # the `k.url != p.url` guard.
  def test_liquid_fallback_excludes_posts_and_self_children
    settings = collection_config.merge(
      "flow" => { "layout" => "sidebar-left", "nav_cache" => false }
    )
    jekyll_build(config: settings, files: collection_files) do |site|
      assert_nil site.data["flow_nav"]

      nav = nav_section(page(site, "/"))
      assert_includes nav, 'href="/docs/guide.html"'
      %w[NewsPost DraftDoc FutureDoc PrivateDoc].each { |title| refute_includes nav, title }

      dup_nav = nav_section(doc(site, "/docs/dup-root.html"))
      assert_equal 1, dup_nav.scan('href="/docs/dup-child.html"').size

      guide = doc(site, "/docs/guide.html")
      assert_includes guide, 'class="flow-children-toc"'
      assert_includes guide, 'href="/docs/guide/install.html"'
      refute_includes guide, "DraftDoc"
      refute_includes guide, "FutureDoc"

      install = doc(site, "/docs/guide/install.html")
      breadcrumb = install[%r{class="breadcrumb.*?</nav>}m]
      assert_includes breadcrumb, 'href="/docs/guide.html"'
      assert_includes breadcrumb, "Guide"

      navbar = page(site, "/navbar.html")
      assert_includes navbar, 'href="/docs/guide.html"'
      %w[NewsPost DraftDoc FutureDoc PrivateDoc].each { |title| refute_includes navbar, title }

      cycle_links = nav.scan('href="/cycle-child.html"').size
      assert_operator cycle_links, :>=, 1
      assert_operator cycle_links, :<=, 4
    end
  end

  def test_liquid_fallback_honors_jekyll_publish_settings
    settings = collection_config.merge(
      "future" => true,
      "unpublished" => true,
      "flow" => { "layout" => "sidebar-left", "nav_cache" => false }
    )
    jekyll_build(config: settings, files: collection_files) do |site|
      guide = doc(site, "/docs/guide.html")

      assert_includes guide, "DraftDoc"
      assert_includes guide, "FutureDoc"
      refute_includes nav_section(page(site, "/")), "PrivateDoc"
    end
  end

  # flow.title_heading: true renders <h1 class="title"> from front
  # matter; per-page `title_heading: false` and layout-level opt-outs
  # (archive-index renders its own h1) both suppress it.
  def test_title_heading_opt_in_and_opt_outs
    settings = collection_config.merge(
      "flow" => { "layout" => "sidebar-left", "title_heading" => true }
    )
    jekyll_build(config: settings, files: collection_files) do |site|
      assert_includes page(site, "/"), '<h1 class="title">Home</h1>'
      assert_includes doc(site, "/docs/guide.html"), '<h1 class="title">Guide</h1>'
      assert_includes page(site, "/heading-bare.html"), '<h1 class="title">HeadingBare</h1>'
      assert_includes page(site, "/heading-right.html"), '<h1 class="title">HeadingRight</h1>'
      assert_includes page(site, "/heading-topnav.html"), '<h1 class="title">HeadingTopnav</h1>'

      assert_equal 0, page(site, "/noheading.html").scan("<h1").size
      assert_equal 1, page(site, "/archive-idx.html").scan("<h1").size
      assert_equal 1, page(site, "/search-page.html").scan("<h1").size
    end
  end

  def test_title_heading_off_by_default
    jekyll_build(config: collection_config, files: collection_files) do |site|
      assert_equal 0, page(site, "/").scan("<h1").size
      assert_includes page(site, "/heading-opt-in.html"), '<h1 class="title">HeadingOptIn</h1>'
    end
  end
end
