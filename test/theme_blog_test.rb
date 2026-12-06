# frozen_string_literal: true

require "test_helper"

class ThemeBlogTest < Minitest::Test
  def config
    {
      "title" => "Blog Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => { "layout" => "sidebar-left" },
      "client_search" => { "enabled" => false }
    }
  end

  def files(with_paginator: false, empty_items: false)
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents "Welcome"
      end
      file "_posts/2026-01-02-newest.md" do
        frontmatter("layout" => "post", "title" => "Newest")
        contents "# Newest headline\n\nNewest summary."
      end
      file "_posts/2025-01-01-older.md" do
        frontmatter("layout" => "post", "title" => "Older")
        contents "Older **summary** with <em>markup</em> & characters."
      end
      file "blog.md" do
        frontmatter("layout" => "blog", "title" => "Updates",
                    "subtitle" => "Latest news", "permalink" => "/blog/",
                    "test_paginator" => with_paginator,
                    "test_empty_paginator" => empty_items, "nav_exclude" => true)
        contents ""
      end
      if with_paginator
        file "_plugins/test_paginator.rb" do
          contents <<~RUBY
            Jekyll::Hooks.register :site, :post_read do |site|
              blog = site.pages.find { |page| page.data["test_paginator"] }
              next unless blog

              empty_items = blog.data["test_empty_paginator"]
              paginator = {
                "items" => empty_items ? [] :
                  site.posts.docs.select { |post| post.data["title"] == "Newest" },
                "total_indexes" => empty_items ? 1 : 3,
                "previous" => empty_items ? nil : { "page" => { "url" => "/blog/page1/" } },
                "next" => empty_items ? nil : { "page" => { "url" => "/blog/page3/" } },
                "trail" => empty_items ? [] : [
                  { "num" => 1, "page" => { "url" => "/blog/" }, "current" => false },
                  { "num" => 2, "page" => { "url" => "/blog/page2/" }, "current" => true },
                  { "num" => 3, "page" => { "url" => "/blog/page3/" }, "current" => false }
                ]
              }
              blog.define_singleton_method(:pager) { paginator }
            end
          RUBY
        end
      end
    end
  end

  def page(site, url)
    site.pages.find { |candidate| candidate.url == url }.output
  end

  def test_blog_layout_falls_back_to_site_posts_without_paginator
    settings = config.merge("flow" => { "layout" => "sidebar-left", "title_heading" => true })
    jekyll_build(config: settings, files: files) do |site|
      html = page(site, "/blog/")

      assert_includes html, "<h1 class=\"title\">Updates</h1>"
      assert_includes html, "Latest news"
      assert_includes html, "Newest"
      assert_includes html, "Newest headline"
      assert_includes html, "Older"
      assert_includes html, "Older summary with markup &amp; characters."
      refute_includes html, "**summary**"
      assert_includes html, 'aria-label="Read more: Older"'
      assert_equal 1, html.scan("<h1").size
      refute_includes html, 'aria-label="pagination"'
    end
  end

  def test_blog_layout_uses_paginate_v3_payload
    jekyll_build(config: config, files: files(with_paginator: true)) do |site|
      html = page(site, "/blog/")

      assert_includes html, "Newest"
      refute_includes html, "Older"
      assert_equal 1, html.scan("<h1").size
      assert_includes html, '<a href="/blog/page1/" class="pagination-previous">Previous</a>'
      assert_includes html, '<a href="/blog/page3/" class="pagination-next">Next</a>'
      assert_includes html, 'href="/blog/" aria-label="Goto page 1"'
      current_page = '<span class="pagination-link is-current" aria-label="Page 2" ' \
                     'aria-current="page">2</span>'
      assert_includes html, current_page
      refute_includes html, '<a class="pagination-link is-current"'
    end
  end

  def test_empty_paginator_items_do_not_fall_back_to_all_site_posts
    jekyll_build(config: config, files: files(with_paginator: true, empty_items: true)) do |site|
      html = page(site, "/blog/")

      assert_includes html, "No posts yet."
      refute_includes html, "Newest"
      refute_includes html, "Older"
      refute_includes html, 'aria-label="pagination"'
    end
  end
end
