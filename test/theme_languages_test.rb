# frozen_string_literal: true

require "test_helper"
require "jekyll-i18n-flow"

# The theme's own translations in _data/flow_texts.
class ThemeLanguagesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  TEXTS = Jekyll::I18nFlow::Catalog.new(File.join(ROOT, "_data/flow_texts"))
  TEMPLATES = Dir[File.join(ROOT, "{_includes,_layouts}/**/*.html")].to_h do |path|
    [path, File.read(path)]
  end

  def files(lang)
    jekyll_files do
      { "home" => {}, "english" => { "lang" => "en" }, "danish" => { "lang" => "da-DK" },
        "german" => { "lang" => "de" }, "spanish" => { "lang" => "es-MX" },
        "french" => { "lang" => "fr" }, "arabic" => { "lang" => "ar-EG" },
        "hindi" => { "lang" => "hi" }, "chinese" => { "lang" => "zh-CN" },
        "persian" => { "lang" => "fa" }, "swedish" => { "lang" => "sv" } }.each do |name, data|
        file "#{name}.md" do
          frontmatter({ "layout" => "default", "title" => name, "permalink" => "/#{name}/",
                        "last_modified" => "2026-03-04" }.merge(data))
          contents "{% include post_list.html source=\"all\" %}"
        end
      end
      file "blog.md" do
        frontmatter("layout" => "blog", "permalink" => "/blog/")
        contents ""
      end
      file "old.md" do
        frontmatter("layout" => "archive", "title" => "Old", "permalink" => "/old/",
                    "archive_link_current" => "/home/")
        contents "Old text"
      end
      file "archive.md" do
        frontmatter("layout" => "archive-index", "permalink" => "/archive/")
        contents ""
      end
      file "_posts/2026-05-14-first.md" do
        frontmatter("layout" => "default", "title" => "First", "lang" => lang)
        contents "Post"
      end
    end
  end

  # No `plugins:`: the texts must work with `theme:` alone.
  def build(lang: "da", flow: {})
    config = { "title" => "Site", "url" => "http://example.test", "lang" => lang,
               "theme" => "jekyll-theme-flow",
               "plugins" => %w[jekyll-client-search jekyll-icon-flow],
               "flow" => { "layout" => "topnav" }.merge(flow) }
    jekyll_build(config: config, files: files(lang)) do |site|
      yield ->(name) { site.pages.find { |page| page.url == "/#{name}/" }.output }
    end
  end

  def test_every_language_has_every_text
    assert_empty Jekyll::I18nFlow::LocaleCheck.new(TEXTS).problems
  end

  def test_templates_and_language_files_have_the_same_texts
    english = TEXTS.locale("en")
    used = TEMPLATES.values.flat_map do |html|
      html.scan(/flow_texts\.(\w+) \| default: "([^"]*)"/)
    end.uniq

    assert_equal(english.reject { |key, _| key.start_with?("month_") }.sort, used.sort)
    TEMPLATES.each do |path, html|
      assert_empty html.scan(/flow_labels\.\w+ \| default: "/),
                   "#{path} skips the theme's translation"
    end
  end

  def test_a_danish_site_is_danish_without_settings
    build do |page|
      home = page.call("home")

      ["Gå til hovedindhold</a>", 'aria-label="Hovedmenu"', ">Læs mere</a>", "14. maj 2026",
       "Siden er sidst ændret: 4. marts 2026</p>", "Siden bruger <a"].each do |text|
        assert_includes home, text
      end
      assert_includes page.call("blog"), '<h1 class="title">Blog</h1>'
      assert_includes page.call("blog"), "14. maj 2026"
      assert_includes page.call("old"), "Dette er en arkiveret version."
      assert_includes page.call("old"), ">Se den gældende version</a>"
      assert_includes page.call("old"), "(gældende)"
      assert_includes page.call("archive"), '<h1 class="title">Arkiv</h1>'
      assert_includes page.call("archive"), "erstattet af"
    end
  end

  def test_each_page_follows_its_own_language
    build(lang: "en") do |page|
      assert_includes page.call("home"), "Page last modified: 4 March 2026</p>"
      assert_includes page.call("home"), "May 14, 2026"
      assert_includes page.call("danish"), "Siden er sidst ændret: 4. marts 2026</p>"
      assert_includes page.call("swedish"), "Skip to main content"
    end
    build { |page| assert_includes page.call("swedish"), "Gå til hovedindhold" }
  end

  def test_spanish_german_and_french_pages
    build do |page|
      { "spanish" => ["Saltar al contenido principal</a>", "14 de mayo de 2026",
                      "Última modificación: 4 de marzo de 2026</p>"],
        "german" => ["Zum Hauptinhalt springen</a>", "14. Mai 2026",
                     "Zuletzt geändert: 4. März 2026</p>"],
        "french" => ["Aller au contenu principal</a>", "14 mai 2026",
                     "Dernière modification\u00A0: 4 mars 2026</p>"] }.each do |name, texts|
        texts.each { |text| assert_includes page.call(name), text }
      end
    end
  end

  def test_arabic_hindi_and_chinese_pages
    build do |page|
      { "arabic" => ["انتقل إلى المحتوى الرئيسي</a>", "14 مايو 2026",
                     "آخر تعديل: 4 مارس 2026</p>"],
        "hindi" => ["मुख्य सामग्री पर जाएँ</a>", "14 मई 2026",
                    "पिछला संशोधन: 4 मार्च 2026</p>"],
        "chinese" => ["跳到主要内容</a>", "2026年5月14日",
                      "最后修改： 2026年3月4日</p>"] }.each do |name, texts|
        texts.each { |text| assert_includes page.call(name), text }
      end
    end
  end

  def test_texts_are_in_the_languages_own_script
    { "ar" => /\p{Arabic}/, "hi" => /\p{Devanagari}/, "zh" => /\p{Han}/ }.each do |lang, script|
      TEXTS.locale(lang).except("post_date", "modified_date").each do |key, text|
        assert_match script, text, "#{lang}: #{key}"
      end
    end
  end

  def test_only_right_to_left_languages_are_mirrored
    build do |page|
      assert_includes page.call("arabic"), '<html lang="ar-EG" dir="rtl"'
      assert_includes page.call("persian"), '<html lang="fa" dir="rtl"'
      %w[home english hindi chinese].each { |name| refute_includes page.call(name), 'dir="rtl"' }
    end
  end

  # The LCARS frame is drawn for one direction.
  def test_lcars_mirrors_the_content_but_not_the_frame
    build(flow: { "layout" => "sidebar-left", "lcars" => true }) do |page|
      refute_match(/<html[^>]*dir=/, page.call("arabic"))
      assert_includes page.call("arabic"), 'id="main-content" dir="rtl">'
      refute_includes page.call("home"), 'dir="rtl"'
    end
  end

  # `left` and `right` don't follow the page's direction; `inline-start` does.
  def test_the_stylesheet_works_in_both_directions
    rules = File.readlines(File.join(ROOT, "_sass/flow.scss"), chomp: true)
    sided = /(^|[\s-])(left|right)\s*:|(float|text-align):\s*(left|right)/

    assert_empty rules.grep(sided).grep_v(/--bulma-/)
  end

  def test_the_sites_own_texts_win_in_their_language_only
    labels = { "da" => { "read_more" => "Mere her", "month_5" => "MAJ" } }
    build(flow: { "labels" => labels, "last_edit_format" => "%B %Y",
                  "archive" => { "banner" => "Gammel" } }) do |page|
      assert_includes page.call("home"), ">Mere her</a>"
      assert_includes page.call("home"), "14. MAJ 2026"
      assert_includes page.call("home"), "sidst ændret: marts 2026</p>"
      assert_includes page.call("danish"), ">Mere her</a>"
      assert_includes page.call("english"), ">Read more</a>"
      assert_includes page.call("old"), "Gammel"
    end
  end

  def test_a_site_can_add_a_language
    labels = { "sv" => { "menu" => "Meny", "month_3" => "mars" } }
    build(lang: "sv", flow: { "labels" => labels }) do |page|
      assert_includes page.call("home"), ">Meny</span>"
      assert_includes page.call("home"), "4 mars 2026</p>"
      assert_includes page.call("home"), ">Skip to main content</a>"
      assert_includes page.call("english"), ">Menu</span>"
    end
  end
end
