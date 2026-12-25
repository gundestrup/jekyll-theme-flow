# frozen_string_literal: true

require "test_helper"

# Portfolio shell: fixed section menu, hero, per-language values, hooks.
class ThemePortfolioTest < Minitest::Test
  PORTFOLIO = {
    "hero" => {
      "image" => "/assets/me.png",
      "image_alt" => { "da" => "Portræt", "en" => "Portrait" },
      "title" => "Jane <Doe>",
      "subtitle" => { "da" => "Læge", "en" => "Physician" }
    },
    "nav" => {
      "da" => [{ "title" => "Om mig", "url" => "/#about" }],
      "en" => [{ "title" => "About me", "url" => "/en/#about" }]
    },
    "languages" => [
      { "lang" => "da", "label" => "Dansk", "url" => "/" },
      { "lang" => "en", "label" => "English", "flag" => "🇬🇧", "url" => "/en/" }
    ],
    "social" => [
      { "title" => "Code", "url" => "https://example.test/code", "icon" => "home" },
      { "title" => "Papers", "url" => "https://example.test/p", "icon_class" => "si si-x" },
      { "title" => "Blog", "url" => "https://example.test/b" }
    ]
  }.freeze

  def config(portfolio: PORTFOLIO, flow: {}, site: {})
    {
      "title" => "Portfolio Site",
      "url" => "http://example.test",
      "lang" => "da",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => { "layout" => "portfolio", "portfolio" => portfolio }.merge(flow),
      "client_search" => { "enabled" => false }
    }.merge(site)
  end

  def files(extra = {})
    pages = {
      "index.md" => [{ "title" => "Forside", "ref" => "home" }, "Velkommen"],
      "en/index.md" => [{ "title" => "Home", "lang" => "en", "ref" => "home" }, "Welcome"],
      "about.md" => [{ "title" => "Om", "ref" => "about", "permalink" => "/about/" }, "Om"],
      "en/about.md" => [{ "title" => "About", "lang" => "en", "ref" => "about",
                          "permalink" => "/en/about/" }, "About"],
      "plain.md" => [{ "title" => "Plain", "flow_hero" => false,
                       "permalink" => "/plain/" }, "Plain"],
      "topnav.md" => [{ "title" => "Top", "layout" => "topnav", "permalink" => "/top/" }, "Top"]
    }
    jekyll_files do
      pages.each do |path, (matter, body)|
        file path do
          frontmatter({ "layout" => "default" }.merge(matter))
          contents body
        end
      end
      extra.each { |path, body| file(path) { contents body } }
    end
  end

  def build(extra_files: {}, **options)
    jekyll_build(config: config(**options), files: files(extra_files)) do |site|
      yield ->(url) { site.pages.find { |page| page.url == url }.output }
    end
  end

  def test_renders_fixed_menu_hero_and_centred_column
    build do |page|
      html = page.call("/")

      assert_includes html, '<html lang="da" class="has-navbar-fixed-top">'
      assert_includes html, "navbar is-fixed-top"
      assert_match(%r{href="/#about"[^>]*>Om mig</a>}, html)
      assert_includes html, '<img class="is-rounded" src="/assets/me.png" alt="Portræt">'
      assert_includes html, '<p class="subtitle is-4">Læge</p>'
      assert_includes html, 'id="main-content"'
      assert_includes html, "Velkommen"
    end
  end

  def test_values_follow_the_page_language
    build do |page|
      html = page.call("/en/")

      assert_match(%r{href="/en/#about"[^>]*>About me</a>}, html)
      refute_includes html, "Om mig"
      assert_includes html, "Physician"
      assert_includes html, 'alt="Portrait"'
      assert_includes html, 'flow-brand" href="/en/"'
    end
  end

  def test_missing_language_falls_back_to_the_site_language
    hero = { "subtitle" => { "da" => "Læge" } }
    build(portfolio: PORTFOLIO.merge("hero" => hero)) do |page|
      assert_includes page.call("/en/"), '<p class="subtitle is-4">Læge</p>'
    end
  end

  def test_plain_values_work_without_languages
    portfolio = { "hero" => { "subtitle" => "Designer" },
                  "nav" => [{ "title" => "Work", "url" => "/#work" }] }
    build(portfolio: portfolio) do |page|
      html = page.call("/")

      assert_includes html, '<p class="subtitle is-4">Designer</p>'
      assert_match(%r{href="/#work"[^>]*>Work</a>}, html)
      refute_includes html, "flow-lang-switch"
    end
  end

  def test_language_switch_links_to_the_page_twin_or_language_root
    build do |page|
      switch = ->(url) { page.call(url)[/<a class="navbar-item flow-lang-switch"[^>]*>/] }

      assert_includes switch.call("/about/"), 'href="/en/about/"'
      assert_includes switch.call("/en/about/"), 'href="/about/"'
      assert_includes switch.call("/plain/"), 'href="/en/"'
      assert_includes switch.call("/plain/"), 'data-lang="en"'
    end
  end

  def test_hero_title_is_the_h1_on_language_roots_only
    build do |page|
      assert_includes page.call("/"), '<h1 class="title is-2">Jane &lt;Doe&gt;</h1>'
      assert_includes page.call("/en/"), '<h1 class="title is-2">'
      assert_includes page.call("/about/"), '<p class="title is-2">Jane &lt;Doe&gt;</p>'
    end
  end

  def test_one_h1_per_page_with_title_heading_enabled
    build(flow: { "title_heading" => true }) do |page|
      ["/", "/en/", "/about/", "/plain/"].each do |url|
        assert_equal 1, page.call(url).scan("<h1").size, url
      end
    end
  end

  def test_home_has_an_h1_without_a_hero_title
    build(portfolio: PORTFOLIO.merge("hero" => {})) do |page|
      assert_includes page.call("/"), '<h1 class="is-sr-only">Portfolio Site</h1>'
      refute_includes page.call("/about/"), "<h1"
    end
  end

  def test_hero_can_be_switched_off_per_page_and_site
    build { |page| refute_includes page.call("/plain/"), "flow-hero" }
    build(portfolio: PORTFOLIO.merge("hero" => false)) do |page|
      refute_includes page.call("/"), "flow-hero"
    end
  end

  def test_social_links_support_icons_icon_fonts_and_text
    build do |page|
      social = page.call("/")[%r{<div class="flow-social">.*?</div>}m]

      assert_match(%r{example.test/code" aria-label="Code"><svg}, social)
      assert_includes social, '<i class="si si-x" aria-hidden="true"></i>'
      assert_match(%r{example.test/b">Blog</a>}, social)
    end
  end

  def test_hooks_replace_the_image_and_extend_the_hero
    hooks = { "_includes/hero_image_custom.html" => "<b>custom image</b>",
              "_includes/hero_custom.html" => "<b>extra</b>" }
    build(extra_files: hooks) do |page|
      html = page.call("/")

      assert_includes html, "<b>custom image</b></figure>"
      refute_includes html, "/assets/me.png"
      assert_includes html, "<b>extra</b>"
    end
  end

  def test_without_nav_it_falls_back_to_the_page_menu
    build(portfolio: { "hero" => { "title" => "Jane" } }) do |page|
      html = page.call("/")

      refute_includes html, "is-fixed-top"
      refute_includes html, "has-navbar-fixed-top"
      assert_includes html, 'href="/about/"'
    end
  end

  def test_works_with_no_portfolio_config_at_all
    build(portfolio: nil) do |page|
      assert_includes page.call("/"), "Velkommen"
    end
  end

  def test_skip_link_text_is_localizable
    build(flow: { "labels" => { "da" => { "skip_link" => "Gå til indhold" },
                                "en" => { "skip_link" => "Skip" } } }) do |page|
      assert_includes page.call("/"), ">Gå til indhold</a>"
      assert_includes page.call("/en/"), ">Skip</a>"
    end
    build do |page|
      assert_includes page.call("/"), ">Gå til hovedindhold</a>"
      assert_includes page.call("/en/"), ">Skip to main content</a>"
    end
  end

  def test_other_shells_are_unaffected
    build do |page|
      html = page.call("/top/")

      assert_includes html, '<html lang="da">'
      refute_includes html, "flow-hero"
      refute_includes html, "is-fixed-top"
    end
  end

  def test_named_layout_and_baseurl
    nav = { "nav" => [{ "title" => "Work", "url" => "/#work" }] }
    settings = config(portfolio: nav, flow: { "layout" => "bare" },
                      site: { "baseurl" => "/base" })
    pages = jekyll_files do
      file "index.md" do
        frontmatter("layout" => "portfolio", "title" => "Home")
        contents "Hi"
      end
    end
    jekyll_build(config: settings, files: pages) do |site|
      html = site.pages.find { |page| page.url == "/" }.output

      assert_includes html, 'href="/base/#work"'
      assert_includes html, "flow-hero"
    end
  end
end
