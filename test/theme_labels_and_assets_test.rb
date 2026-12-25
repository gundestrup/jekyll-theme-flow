# frozen_string_literal: true

require "test_helper"

# Translatable theme texts, and no files for features a site doesn't use.
class ThemeLabelsAndAssetsTest < Minitest::Test
  LCARS = %w[assets/css/lcars.css assets/css/lcars-skin.css
             assets/fonts/antonio-400-700.woff2].freeze
  SEARCH = %w[search-index.json assets/client-search-base.js].freeze

  def config(flow: {}, site: {})
    {
      "title" => "Label Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => { "layout" => "topnav" }.merge(flow)
    }.merge(site)
  end

  def files(extra = {})
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home", "lang" => "da")
        contents "{% include post_list.html source=\"all\" %}"
      end
      file "en.md" do
        frontmatter("layout" => "blog", "title" => "Blog", "lang" => "en", "permalink" => "/en/")
        contents ""
      end
      file "_posts/2026-01-01-first.md" do
        frontmatter("layout" => "default", "title" => "First")
        contents "Post"
      end
      extra.each { |path, body| file(path) { contents body } }
    end
  end

  def build(extra_files: {}, **options)
    jekyll_build(config: config(**options), files: files(extra_files)) do |site|
      yield site, ->(url) { site.pages.find { |page| page.url == url }.output }
    end
  end

  def written(site, paths)
    paths.select { |path| File.exist?(File.join(site.dest, path)) }
  end

  def test_labels_follow_the_page_language_and_default_to_the_themes_texts
    labels = { "da" => { "menu" => "Vis menu", "read_more" => "Læs mere" },
               "en" => { "read_more" => "Continue" } }
    build(flow: { "labels" => labels }) do |_site, page|
      home = page.call("/")

      assert_includes home, ">Vis menu</span>"
      assert_includes home, 'aria-label="Læs mere: First">Læs mere</a>'
      assert_includes home, ">Gå til hovedindhold</a>"
      assert_includes page.call("/en/"), 'aria-label="Continue: First">Continue</a>'
      assert_includes page.call("/en/"), ">Menu</span>"
    end
  end

  def test_one_set_of_labels_applies_to_every_language
    build(flow: { "labels" => { "menu" => "Menu & more" } }) do |_site, page|
      assert_includes page.call("/"), ">Menu &amp; more</span>"
      assert_includes page.call("/en/"), ">Menu &amp; more</span>"
    end
  end

  def test_footer_title_can_be_hidden
    build { |_site, page| assert_includes page.call("/"), "<p>Label Site</p>" }
    build(flow: { "footer_title" => false, "footer_text" => "Mine" }) do |_site, page|
      refute_includes page.call("/"), "<p>Label Site"
      assert_includes page.call("/"), "<p>Mine</p>"
    end
  end

  def test_unused_features_write_no_files
    build do |site, _page|
      assert_empty written(site, LCARS + SEARCH)
      assert_equal ["assets/css/theme.css"], written(site, ["assets/css/theme.css"])
    end
  end

  def test_lcars_files_are_written_with_the_skin
    build(flow: { "lcars" => true, "layout" => nil }) do |site, _page|
      assert_equal LCARS, written(site, LCARS)
    end
  end

  def test_light_theme_opts_out_of_lcars_files
    build(flow: { "lcars" => true, "theme" => "light" }) do |site, _page|
      assert_empty written(site, LCARS)
    end
  end

  def test_a_sites_own_file_at_a_skin_path_is_kept
    build(extra_files: { "assets/css/lcars.css" => "/* mine */" }) do |site, _page|
      assert_includes File.read(File.join(site.dest, "assets/css/lcars.css")), "mine"
    end
  end

  def test_any_client_search_settings_keep_the_search_files
    build(site: { "client_search" => { "include_pages" => true } }) do |site, _page|
      assert_equal SEARCH, written(site, SEARCH)
    end
  end
end
