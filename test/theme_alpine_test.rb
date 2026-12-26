# frozen_string_literal: true

require "test_helper"
require "open3"
require "tmpdir"

begin
  require "webrick"
rescue LoadError
  # HTTP-served browser tests skip when WEBrick is unavailable.
end

# Browser-level regression tests: builds a real fixture site, serves it
# over HTTP with WEBrick, and loads pages in headless Chrome so the
# vendored Alpine.js actually executes. Verifies that the emitted Alpine
# markup produces the expected runtime behavior — x-cloak removal,
# active-trail expansion, aria-expanded bindings, the burger drawer, and
# sidebar toggle clicks. Browser tests are skipped when no Chrome or
# Chromium binary is available (CI ubuntu-latest ships google-chrome).
class ThemeAlpineTest < Minitest::Test
  CHROME_CANDIDATES = [
    ENV.fetch("CHROME_PATH", nil),
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium"
  ].compact.freeze
  CHROME_NAMES = %w[google-chrome google-chrome-stable chromium chromium-browser chrome].freeze

  def config(nav_cache: true)
    {
      "title" => "Alpine Site",
      "url" => "http://example.test",
      "theme" => "jekyll-theme-flow",
      "plugins" => %w[jekyll-client-search jekyll-icon-flow jekyll-theme-flow],
      "flow" => { "layout" => "sidebar-left", "nav_cache" => nav_cache },
      "client_search" => { "enabled" => false }
    }
  end

  def files
    jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents "Welcome"
      end
      file "deep.md" do
        frontmatter("layout" => "default", "title" => "Deep",
                    "permalink" => "/deep/", "nav_order" => 2)
        contents "Deep root"
      end
      file "deep-child.md" do
        frontmatter("layout" => "default", "title" => "DeepChild",
                    "parent" => "Deep", "permalink" => "/deep/child/")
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
      file "other.md" do
        frontmatter("layout" => "default", "title" => "Other",
                    "permalink" => "/other/", "nav_order" => 3)
        contents "Other root"
      end
      file "other-child.md" do
        frontmatter("layout" => "default", "title" => "OtherChild",
                    "parent" => "Other", "permalink" => "/other/child/")
        contents "Other child"
      end
      # Injected clicks exercise Alpine's event handlers inside headless
      # Chrome. `alpine:initialized` fires during DOMContentLoaded — before
      # the load event — so the clicks land before --dump-dom snapshots the
      # document and no timer is needed. The active trail starts expanded
      # (Toggle Deep true -> clicked closed), the unrelated branch starts
      # collapsed (Toggle Other false -> clicked open), and the burger only
      # opens the drawer. If Alpine never runs, the bound :aria-expanded
      # attributes stay unparsed and the clicks are harmless no-ops.
      file "click-test.md" do
        frontmatter("layout" => "default", "title" => "ClickTest",
                    "parent" => "DeepGrandchild", "nav_exclude" => true,
                    "permalink" => "/deep/child/grandchild/click-test/")
        contents <<~HTML
          <script>
          document.addEventListener('alpine:initialized', function () {
            var burger = document.querySelector(
              '.navbar.is-hidden-desktop .navbar-burger');
            if (burger && burger.getAttribute('aria-expanded') !== 'true') {
              burger.click();
            }
            var toggles = document.querySelectorAll(
              '.flow-sidebar button[aria-expanded]');
            for (var i = 0; i < toggles.length; i++) {
              var button = toggles[i];
              var label = button.querySelector('.is-sr-only');
              var name = label ? label.textContent.trim() : '';
              if (name === 'Toggle Deep' &&
                  button.getAttribute('aria-expanded') === 'true') {
                button.click();
              }
              if (name === 'Toggle Other' &&
                  button.getAttribute('aria-expanded') === 'false') {
                button.click();
              }
            }
          });
          </script>
        HTML
      end
    end
  end

  def page(site, url)
    site.pages.find { |candidate| candidate.url == url }.output
  end

  def chrome_bin
    return @chrome_bin if defined?(@chrome_bin)

    @chrome_bin = CHROME_CANDIDATES.find { |path| File.executable?(path) } ||
                  CHROME_NAMES.find do |name|
                    system("/usr/bin/env", name, "--version",
                           out: File::NULL, err: File::NULL)
                  end
  end

  # headless Chrome occasionally dies during teardown (crashpad/allocator
  # noise); a single retry keeps that flake from failing the suite.
  def chrome_dom(url, width: 800)
    Dir.mktmpdir do |profile|
      args = [
        "/usr/bin/env", chrome_bin,
        "--headless=new", "--disable-gpu", "--no-sandbox",
        "--no-first-run", "--no-default-browser-check",
        "--user-data-dir=#{profile}", "--window-size=#{width},800",
        "--dump-dom", url
      ]
      output = errors = nil
      2.times do |attempt|
        output, errors, status = Open3.capture3(*args)
        return output if status.success? || attempt == 1
      end
      flunk "headless Chrome failed: #{errors.lines.last(3).join}"
    end
  end

  def with_server(dest)
    skip "WEBrick is needed to serve the fixture site" unless defined?(WEBrick)

    server = WEBrick::HTTPServer.new(
      BindAddress: "127.0.0.1", Port: 0, DocumentRoot: dest,
      Logger: WEBrick::Log.new(File::NULL), AccessLog: []
    )
    thread = Thread.new { server.start }
    deadline = Time.now + 5
    sleep 0.05 until server.status == :Running || Time.now > deadline
    raise "WEBrick did not start" unless server.status == :Running

    yield "http://127.0.0.1:#{server.listeners.first.addr[1]}"
  ensure
    server&.shutdown
    thread&.join(5)
  end

  # Static markup check (runs everywhere): every collapsible branch must
  # pair its open state with an :aria-expanded toggle and an x-cloaked
  # x-show panel, or Alpine could not drive it consistently.
  def test_toggle_markup_pairs_expanded_binding_with_cloaked_panel
    jekyll_build(config: config, files: files) do |site|
      html = page(site, "/deep/child/grandchild/leaf/")
      branches = html.scan('<li x-data="{ open: ').size

      assert_operator branches, :>=, 2
      assert_equal branches,
                   html.scan('@click="open = !open" :aria-expanded="open"').size
      assert_equal branches, html.scan('x-show="open" x-cloak').size
    end
  end

  def test_alpine_expands_active_trail_and_removes_x_cloak
    skip "no Chrome/Chromium binary found" unless chrome_bin

    jekyll_build(config: config, files: files) do |site|
      with_server(site.dest) do |origin|
        dom = chrome_dom("#{origin}/deep/child/grandchild/leaf/")

        assert_operator dom.scan('aria-expanded="true"').size, :>=, 3
        assert_match(/aria-expanded="false".{0,300}Toggle Other</m, dom)
        assert_includes dom, 'aria-current="page"'
        assert_includes dom, "is-open"
        cloaked = dom.scan(/<div x-show[^>]*>/).select do |tag|
          tag.include?("x-cloak")
        end
        assert_empty cloaked, "x-cloak attributes should be removed by Alpine"
      end
    end
  end

  def test_alpine_handles_burger_and_sidebar_toggle_clicks
    skip "no Chrome/Chromium binary found" unless chrome_bin

    jekyll_build(config: config, files: files) do |site|
      with_server(site.dest) do |origin|
        dom = chrome_dom("#{origin}/deep/child/grandchild/click-test/")

        # Burger click opened the drawer: the computed class on <aside> no
        # longer hides it below desktop. The :class directive attribute itself
        # keeps the literal 'is-hidden-touch': !menu expression, so match
        # only the class attribute's value.
        aside_class = dom[/<aside[^>]*\bclass="([^"]*)"/, 1]
        assert aside_class, "sidebar element missing"
        refute_includes aside_class.split, "is-hidden-touch"
        # The expanded ancestor was clicked closed; the collapsed sibling
        # branch was clicked open.
        assert_match(/aria-expanded="false".{0,300}Toggle Deep</m, dom)
        assert_match(/aria-expanded="true".{0,300}Toggle Other</m, dom)
      end
    end
  end

  # Records whether the side menu shows at load, after a click on the menu
  # button and after a click on the page. Alpine updates the page between the
  # listeners of a real click, but not of a scripted one, so the script shows
  # the menu itself before the click reaches Alpine's outside listener.
  DRAWER_SCRIPT = <<~HTML
    <script>
    document.addEventListener('alpine:initialized', async function () {
      var aside = document.querySelector('.flow-sidebar');
      var burger = document.querySelector('.navbar-burger');
      var shown = function () { return getComputedStyle(aside).display !== 'none'; };
      // Alpine flushes in microtasks; a timer could outlive --dump-dom.
      var flush = async function () {
        for (var i = 0; i < 20; i++) await Promise.resolve();
      };
      var states = [shown()];
      if (burger.offsetWidth > 0) {
        burger.parentElement.addEventListener('click', function () {
          aside.classList.remove('is-hidden-touch');
        });
        burger.click();
        await flush();
        states.push(shown() && burger.getAttribute('aria-expanded') === 'true');
        document.getElementById('main-content').click();
        await flush();
        states.push(shown());
      }
      document.body.dataset.drawer = states.join(' ');
    });
    </script>
  HTML

  # Between Bulma's mobile (768px) and desktop (1024px) breakpoints the side
  # menu is an overlay, so it must start hidden there as well.
  def test_side_menu_is_a_closed_drawer_below_desktop
    skip "no Chrome/Chromium binary found" unless chrome_bin

    pages = jekyll_files do
      %w[sidebar-left sidebar-right].each do |shell|
        file "#{shell}.md" do
          frontmatter("layout" => shell, "title" => shell, "permalink" => "/#{shell}/")
          contents DRAWER_SCRIPT
        end
      end
    end
    jekyll_build(config: config, files: pages) do |site|
      with_server(site.dest) do |origin|
        %w[sidebar-left sidebar-right].each do |shell|
          assert_includes chrome_dom("#{origin}/#{shell}/", width: 1000),
                          'data-drawer="false true false"', "#{shell} at 1000px"
          assert_includes chrome_dom("#{origin}/#{shell}/", width: 1280),
                          'data-drawer="true"', "#{shell} at 1280px"
        end
      end
    end
  end

  # flow.nav_cache: false selects the Liquid fallback pool; the emitted
  # Alpine markup must behave identically.
  def test_alpine_expands_trail_with_nav_cache_disabled
    skip "no Chrome/Chromium binary found" unless chrome_bin

    settings = config(nav_cache: false)
    jekyll_build(config: settings, files: files) do |site|
      with_server(site.dest) do |origin|
        dom = chrome_dom("#{origin}/deep/child/grandchild/leaf/")

        assert_operator dom.scan('aria-expanded="true"').size, :>=, 3
        assert_includes dom, 'aria-current="page"'
      end
    end
  end

  # Same-page links don't reload, so the menu has to close itself. A title
  # wider than the screen must leave the menu button inside it.
  def test_topnav_menu_closes_on_section_links_and_fits_a_long_title
    skip "no Chrome/Chromium binary found" unless chrome_bin

    settings = config.merge(
      "title" => "A very long site title " * 6,
      "aux_links" => { "Section" => "#section" }, "flow" => { "layout" => "topnav" }
    )
    script = <<~HTML
      <script>
      document.addEventListener('alpine:initialized', async function () {
        var burger = document.querySelector('.navbar-burger');
        var state = function () { return burger.getAttribute('aria-expanded'); };
        // Alpine flushes in microtasks; a timer could outlive --dump-dom.
        var flush = async function () {
          for (var i = 0; i < 20; i++) await Promise.resolve();
        };
        burger.click();
        await flush();
        var opened = state();
        document.querySelector('.navbar-menu a[href="#section"]').click();
        await flush();
        document.body.dataset.menu = opened + '-' + state();
        document.body.dataset.fits =
          burger.getBoundingClientRect().right <= window.innerWidth;
      });
      </script>
    HTML
    pages = jekyll_files do
      file "index.md" do
        frontmatter("layout" => "default", "title" => "Home")
        contents script
      end
    end
    jekyll_build(config: settings, files: pages) do |site|
      with_server(site.dest) do |origin|
        dom = chrome_dom("#{origin}/")

        assert_includes dom, 'data-menu="true-false"'
        assert_includes dom, 'data-fits="true"'
      end
    end
  end
end
