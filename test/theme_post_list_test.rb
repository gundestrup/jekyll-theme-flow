# frozen_string_literal: true

require "test_helper"

# The post_list include renders configured teaser lists ("featured" /
# "latest news" Joomla module analog) from `flow.post_lists` — heading,
# source filter (featured flag or category), count, column span,
# excerpt truncation, first-image thumbnails and a more link.
class ThemePostListTest < Minitest::Test
  def config
    {
      "title" => "List Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => {
        "layout" => "sidebar-left",
        "post_lists" => [
          { "id" => "feat", "heading" => "Featured", "source" => "featured",
            "count" => 2, "columns" => 2, "excerpt_chars" => 40 },
          { "id" => "news", "heading" => "Latest", "source" => "news",
            "count" => 1, "columns" => 3, "more_url" => "/news/",
            "more_label" => "All news" }
        ]
      },
      "client_search" => { "enabled" => false }
    }
  end

  def files
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents '{% include post_list.html id="feat" %}{% include post_list.html id="news" %}'
      end
      file "direct.md" do
        frontmatter("layout" => "default", "title" => "Direct")
        contents(
          "{% include post_list.html heading=\"Inline\" source=\"all\" count=1 " \
          "columns=1 thumbnail=false excerpt_chars=15 %}"
        )
      end
      file "cover.md" do
        frontmatter("layout" => "default", "title" => "Cover")
        contents '{% include post_list.html source="pictures" count=1 thumbnail="cover" %}'
      end
      file "category-path.md" do
        frontmatter("layout" => "default", "title" => "CategoryPath")
        contents '{% include post_list.html heading="Design" source="computer/design" count=10 %}'
      end
      file "markdown-image.md" do
        frontmatter("layout" => "default", "title" => "MarkdownImage")
        contents '{% include post_list.html heading="Pictures" source="pictures" count=1 %}'
      end
      file "thumbnail-metadata.md" do
        frontmatter("layout" => "default", "title" => "ThumbnailMetadata")
        contents(
          '{% include post_list.html heading="Metadata thumbnails" ' \
          'source="metadata-thumbnails" count=2 %}'
        )
      end
      file "escaping.md" do
        frontmatter("layout" => "default", "title" => "Escaping")
        contents '{% include post_list.html heading="Esc" source="quotes" count=2 %}'
      end
      file "unknown-id.md" do
        frontmatter("layout" => "default", "title" => "UnknownId")
        contents '{% include post_list.html id="typo" %}'
      end
      file "_posts/2026-01-03-feat-post.md" do
        frontmatter("layout" => "post", "title" => "FeaturedPost",
                    "categories" => %w[news], "featured" => true,
                    "featured_order" => 9, "description" => "Featured intro with **emphasis**.")
        contents(
          "First paragraph of featured content.\n\n" \
          "<img src=\"/img/one.jpg\" alt=\"Dashboard illustration\">"
        )
      end
      file "_posts/2026-01-02-feat-two.md" do
        frontmatter("layout" => "post", "title" => "FeaturedTwo",
                    "categories" => %w[news], "featured" => true, "featured_order" => 6)
        contents "Second **featured** summary."
      end
      file "_posts/2026-01-02-plain-news.md" do
        frontmatter("layout" => "post", "title" => "PlainNews",
                    "categories" => %w[news])
        contents "Plain news summary."
      end
      file "_posts/2026-01-01-family.md" do
        frontmatter("layout" => "post", "title" => "FamilyPost",
                    "categories" => %w[family])
        contents "Family summary."
      end
      file "_posts/2025-12-31-computer-design.md" do
        frontmatter("layout" => "post", "title" => "ComputerDesign",
                    "categories" => %w[computer design])
        contents "Computer design summary."
      end
      file "_posts/2025-12-30-computer-design-child.md" do
        frontmatter("layout" => "post", "title" => "ComputerDesignChild",
                    "categories" => %w[computer design typography])
        contents "Nested computer design summary."
      end
      file "_posts/2025-12-29-family-design.md" do
        frontmatter("layout" => "post", "title" => "FamilyDesign",
                    "categories" => %w[family design])
        contents "Family design summary."
      end
      file "_posts/2025-12-28-markdown-photo.md" do
        frontmatter("layout" => "post", "title" => "MarkdownPhoto",
                    "categories" => %w[pictures])
        contents "Intro.\n\n![First photo](/img/first.jpg)\n\n![Second photo](/img/second.jpg)"
      end
      file "_posts/2025-12-27-quote-title.md" do
        frontmatter("layout" => "post",
                    "title" => 'A "quoted" <img src=x> title',
                    "categories" => %w[quotes],
                    "description" => 'Desc with <em>tag</em> & "quotes"')
        contents "Quoted summary."
      end
      file "_posts/2025-12-26-image-thumbnail.md" do
        frontmatter("layout" => "post", "title" => "ImageThumbnail",
                    "categories" => %w[metadata-thumbnails],
                    "image" => "/img/frontmatter-image.jpg",
                    "image_alt" => "Image field alt")
        contents '<img src="/img/body-image.jpg" alt="Body image alt">'
      end
      file "_posts/2025-12-25-thumbnail-field.md" do
        frontmatter("layout" => "post", "title" => "ThumbnailField",
                    "categories" => %w[metadata-thumbnails],
                    "thumbnail" => "/img/frontmatter-thumbnail.jpg",
                    "thumbnail_alt" => "Thumbnail field alt")
        contents '<img src="/img/body-thumbnail.jpg" alt="Body thumbnail alt">'
      end
    end
  end

  def page(site, url)
    site.pages.find { |candidate| candidate.url == url }.output
  end

  def test_featured_list_renders_heading_cards_and_thumbnail
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "Featured"
      assert_includes html, "FeaturedPost"
      assert_includes html, "FeaturedTwo"
      assert_operator html.index("FeaturedTwo"), :<, html.index("FeaturedPost")
      refute_includes html, "PlainNews"
      refute_includes html, "FamilyPost"
      assert_includes html, 'class="column is-6 is-flex"'
      assert_includes html, '<img src="/img/one.jpg" alt="Dashboard illustration"'
      assert_includes html, '<h3 class="title is-5 mb-1">'
      assert_includes html, 'aria-label="Read more: FeaturedPost"'
      assert_includes html, "Featured intro with emphasis."
      assert_includes html, "Second featured summary."
      refute_includes html, "**featured**"
    end
  end

  def test_category_source_count_and_more_link
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/")
      news = html[%r{Latest(?:(?!</section>).)*}m]

      assert_includes news, "FeaturedPost"
      refute_includes news, "FeaturedTwo" # count: 1 → newest only
      refute_includes news, "PlainNews"
      refute_includes news, "FamilyPost"
      assert_includes news, 'class="column is-4 is-flex"'
      assert_includes news, '<a href="/news/">All news</a>'
    end
  end

  def test_category_source_matches_full_path_and_descendants_only
    jekyll_build(config: config, files: files) do |site|
      post = site.posts.find { |candidate| candidate.data["title"] == "ComputerDesign" }
      assert_equal %w[computer design], post.categories
      html = page(site, "/category-path.html")

      assert_includes html, "ComputerDesign"
      assert_includes html, "ComputerDesignChild"
      refute_includes html, "FamilyDesign"
    end
  end

  def test_direct_params_render_without_config_entry
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/direct.html")

      assert_includes html, "Inline"
      assert_includes html, "FeaturedPost" # source: all → newest first
      assert_includes html, 'class="column is-12 is-flex"'
      refute_includes html, "card-image" # thumbnail: false
      refute_includes html, "FeaturedTwo" # count: 1
      assert_includes html, "Featured int..."
      refute_includes html, "Featured intro with emphasis."
    end
  end

  def test_first_markdown_image_becomes_the_thumbnail
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/markdown-image.html")

      assert_includes html, '<img src="/img/first.jpg" alt="First photo"'
      refute_includes html, 'src="/img/second.jpg"'
    end
  end

  def test_images_are_thumbnails_unless_the_list_asks_for_cover
    jekyll_build(config: config, files: files) do |site|
      thumbnail = page(site, "/markdown-image.html")
      cover = page(site, "/cover.html")

      assert_includes thumbnail, '<div class="card-image flow-post-thumbnail">'
      refute_includes thumbnail, "is-4by3"
      assert_includes cover, '<div class="card-image flow-post-cover">'
      assert_includes cover, '<figure class="image is-4by3">'
      assert_includes cover, 'src="/img/first.jpg"'
    end
  end

  def test_thumbnail_can_be_set_to_cover_in_the_config
    settings = config.tap { |cfg| cfg["flow"]["post_lists"].first["thumbnail"] = "cover" }
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      assert_includes html, "flow-post-cover"
      assert_includes html, "flow-post-thumbnail" # the other list keeps the default
    end
  end

  def test_front_matter_thumbnail_fields_take_precedence_over_body_images
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/thumbnail-metadata.html")

      assert_includes html, '<img src="/img/frontmatter-image.jpg" alt="Image field alt"'
      assert_includes html, '<img src="/img/frontmatter-thumbnail.jpg" alt="Thumbnail field alt"'
      refute_includes html, 'src="/img/body-image.jpg"'
      refute_includes html, 'src="/img/body-thumbnail.jpg"'
    end
  end

  def test_post_derived_values_are_escaped_in_titles_labels_and_excerpts
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/escaping.html")
      list = html[%r{flow-post-list.*?</section>}m]

      assert list, "post list section missing"
      assert_includes list, "A &quot;quoted&quot; &lt;img src=x&gt; title"
      assert_includes list,
                      'aria-label="Read more: A &quot;quoted&quot; &lt;img src=x&gt; title"'
      # markdownify/kramdown smart-quotes "quotes" to “quotes” and encodes
      # & once; a trailing escape would show &amp;amp; instead.
      assert_includes list, "Desc with tag &amp; “quotes”"
      refute_includes list, "&amp;amp;"
      refute_includes list, "<img src=x>"
      refute_includes list, '"quoted"'
    end
  end

  def test_unknown_config_id_does_not_fall_back_to_all_posts
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/unknown-id.html")

      refute_includes html, "flow-post-list"
      refute_includes html, "FeaturedPost"
    end
  end

  def test_empty_selection_renders_nothing
    settings = config.tap do |cfg|
      cfg["flow"]["post_lists"] = [
        { "id" => "none", "heading" => "Nope", "source" => "nonexistent" }
      ]
    end
    files = jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents '{% include post_list.html id="none" %}'
      end
    end
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/")

      refute_includes html, "flow-post-list"
      refute_includes html, "Nope"
    end
  end
end
