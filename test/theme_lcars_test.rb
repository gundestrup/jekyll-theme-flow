# frozen_string_literal: true

require "test_helper"

# flow.lcars — the optional LCARS skin. A single switch: it auto-selects
# the sidebar-left shell (overriding site.flow.layout, while per-page
# flow_layout still wins), implies data-theme="dark" and links the skin
# assets. `flow.theme: light` opts out completely.
class ThemeLcarsTest < Minitest::Test
  def files
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "home", "title" => "Home", "nav_order" => 1)
        contents "Welcome"
      end
      file "section.md" do
        frontmatter("layout" => "default", "title" => "Section", "nav_order" => 2)
        contents "Section page"
      end
      file "child.md" do
        frontmatter("layout" => "default", "title" => "Child", "parent" => "Section")
        contents "Child page"
      end
      file "hidden.md" do
        frontmatter("layout" => "default", "title" => "Hidden", "nav_exclude" => true)
        contents "Hidden"
      end
      file "top.md" do
        frontmatter("layout" => "default", "title" => "TopNav",
                    "flow_layout" => "topnav", "nav_exclude" => true)
        contents "Topnav page"
      end
      file "section/_posts/2025-12-31-sect-post.md" do
        frontmatter("layout" => "post", "title" => "SectPost")
        contents "post in section category"
      end
    end
  end

  def config(extra = {})
    {
      "title" => "Lcars Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-theme-flow],
      "flow" => { "lcars" => true }.merge(extra)
    }
  end

  def page(site, url)
    site.pages.find { |p| p.url == url }.output
  end

  def sidebar_nav(html)
    html[%r{aria-label="section navigation".*?</nav>}m] || ""
  end

  def test_chrome_skin_assets_and_data_theme_emit_when_enabled
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/")

      assert_includes html, '<html lang="en" data-theme="dark">'
      assert_includes html, 'href="/assets/css/lcars.css"'
      assert_includes html, 'href="/assets/css/lcars-skin.css"'
      assert_includes html, 'href="/assets/fonts/antonio-400-700.woff2"'
      assert_includes html, "lcars-fixed-chrome"
      assert_includes html, "lcars-elbow left-bottom"
      assert_includes html, "lcars-nav-top"
      # No flow.layout was configured — lcars auto-selected sidebar-left.
      assert_includes html, "flow-sidebar"
      # Nav roots render as colored lcars-elements; hidden page stays out.
      assert_includes html, "lcars-element button lcars-periwinkle-bg"
      assert_includes html, ">Home</div>"
      assert_includes html, ">Section</div>"
      refute_includes html, ">Hidden</div>"
      # Sidebar = section column carrying the per-section color.
      assert_includes sidebar_nav(html), "--lcars-nav:"
      assert_includes sidebar_nav(html), 'href="/"'
      # The LCARS sidebar is a flow-nav tree (chevron buttons + depth
      # indentation), same contract as the base sidebar.
      assert_includes html, 'class="menu flow-nav px-4 pb-4"'

      # The shipped skin pins chrome + sidebar and is opaque (Bulma's
      # overflow-x on html breaks position: sticky, so it's position:
      # fixed with the gutter reserved on the shell).
      skin = File.read(File.join(site.dest, "assets/css/lcars-skin.css"))
      assert_includes skin, "position: fixed"
      assert_includes skin, "background: #000"
      assert_includes skin, "padding-left: 9.5rem"
      # The skin must beat the base sidebar's content-driven sizing
      # (min-width: min(18rem, 85vw)) or the column outgrows its 9.5rem
      # element+channel geometry and overlaps the content column.
      assert_includes skin, "min-width: 0"
      assert_includes skin, "max-width: none"
      # top + bottom size the pinned column (base height: 100vh overflows
      # below the fold) and the channel replaces the hairline border.
      assert_includes skin, "height: auto"
      assert_includes skin, "border-right: 0"
    end
  end

  def test_sidebar_shows_section_subtree_and_active_item
    jekyll_build(config: config, files: files) do |site|
      nav = sidebar_nav(page(site, "/child.html"))

      assert_includes nav, 'href="/section.html"'
      assert_includes nav, 'href="/child.html"'
      assert_includes nav, 'class="is-active" aria-current="page"'
    end
  end

  # The LCARS sidebar chevrons sit as small black notches in the 2rem
  # channel beside the element (not full-width rows under the bars), and
  # nested links stay on black instead of Bulma's dark/selected fills.
  def test_sidebar_toggle_notch_and_nested_links_are_lcars_styled
    jekyll_build(config: config, files: files) do |site|
      skin = File.read(File.join(site.dest, "assets/css/lcars-skin.css"))

      assert_includes skin, ".flow-sidebar .flow-nav-row > button"
      assert_includes skin, "right: -2rem"
      assert_match(
        /\.flow-sidebar \.menu-list \.menu-list a \{[^}]*background: transparent/,
        skin
      )
    end
  end

  # A page deep under a section's URL (a gallery photo, say) has no parent and
  # categories that name no section: top bar and sidebar go by the URL.
  def test_pages_below_a_section_url_resolve_to_it
    nested = files.merge(jekyll_files do
      file "gallery.md" do
        frontmatter("layout" => "default", "title" => "Gallery", "permalink" => "/gallery/")
        contents "Gallery"
      end
      file "photo.md" do
        frontmatter("layout" => "default", "title" => "Photo", "nav_exclude" => true,
                    "permalink" => "/gallery/laura/photo/", "categories" => ["laura"])
        contents "Photo"
      end
    end)

    jekyll_build(config: config, files: nested) do |site|
      html = site.pages.find { |p| p.url == "/gallery/laura/photo/" }.output
      top = html[%r{aria-label="top-level sections".*?</nav>}m]

      assert_includes top, 'href="/gallery/" aria-current="location"'
      active_section = 'href="/gallery/" class="is-active" aria-current="location"'
      assert_includes sidebar_nav(html), active_section
      assert_equal 1, top.scan("aria-current").size
    end
  end

  def test_posts_resolve_their_section_via_categories
    jekyll_build(config: config, files: files) do |site|
      post = site.posts.find { |p| p.title == "SectPost" }
      nav = sidebar_nav(post.output)

      assert_includes nav, 'href="/section.html"'
      assert_includes nav, "Section"
    end
  end

  def test_lcars_is_off_by_default
    settings = config("lcars" => false)
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      refute_includes html, "lcars-fixed-chrome"
      refute_includes html, "lcars.css"
      refute_includes html, "data-theme"
    end
  end

  def test_explicit_theme_light_opts_out_completely
    settings = config("theme" => "light")
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      refute_includes html, "lcars-fixed-chrome"
      refute_includes html, "lcars.css"
      assert_includes html, 'data-theme="light"'
    end
  end

  def test_explicit_theme_dark_keeps_the_skin
    settings = config("theme" => "dark")
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "lcars-fixed-chrome"
      assert_includes html, 'data-theme="dark"'
    end
  end

  def test_theme_auto_still_activates_the_dark_skin
    settings = config("theme" => "auto")
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "lcars-fixed-chrome"
      assert_includes html, 'data-theme="dark"'
    end
  end

  # An explicit site.flow.layout loses: lcars needs the sidebar-left
  # shell, so the option overrides it for the whole site.
  def test_lcars_overrides_an_explicit_site_layout
    settings = config("layout" => "topnav")
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "lcars-fixed-chrome"
      assert_includes html, "flow-sidebar"
      refute_includes html, 'class="navbar"'
    end
  end

  # Per-page flow_layout still wins — the escape hatch for a chromeless
  # page inside an LCARS site.
  def test_per_page_flow_layout_opts_out_of_the_skin
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/top.html")

      refute_includes html, "lcars-fixed-chrome"
      refute_includes html, "lcars.css"
      refute_includes html, "data-theme"
    end
  end

  # theme: light opts the skin out completely — including the layout
  # override, so a configured shell is honoured.
  def test_light_theme_leaves_the_configured_layout_alone
    settings = config("theme" => "light", "layout" => "topnav")
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      refute_includes html, "lcars-fixed-chrome"
      refute_includes html, "flow-shell"
      assert_includes html, 'class="navbar"'
      assert_includes html, 'data-theme="light"'
    end
  end

  # Without the plugin's precomputed tree the header keeps its own Liquid
  # roots scan; the LCARS sidebar intentionally degrades to showing just
  # the current page (live parent scans can recurse on self-parented
  # titles).
  def test_nav_cache_disabled_keeps_chrome_and_degrades_sidebar
    settings = config("nav_cache" => false)
    jekyll_build(config: settings, files: files) do |site|
      assert_nil site.data["flow_nav"]

      html = page(site, "/")
      assert_includes html, "lcars-nav-top"
      assert_includes html, ">Section</div>"
      refute_includes html, ">SectPost</div>"

      nav = sidebar_nav(page(site, "/child.html"))
      assert_includes nav, 'href="/child.html"'
      refute_includes nav, 'href="/section.html"'
    end
  end
end
