# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "fileutils"
require "json"
require "open3"
require "jekyll-theme-flow"

class ThemePurgeCssTest < Minitest::Test
  Site = Struct.new(:source, :dest)

  def test_command_pins_purgecss_version
    command = Jekyll::ThemeFlow::PurgeCSS.command("/tmp/purgecss.config.js")

    assert_equal "purgecss@#{Jekyll::ThemeFlow::PurgeCSS::VERSION}", command[2]
    assert_equal "/tmp/purgecss.config.js", command.last
  end

  def test_environment_uses_absolute_site_destination
    Dir.mktmpdir do |source|
      site = Site.new(source, "_build")

      assert_equal(
        { Jekyll::ThemeFlow::PurgeCSS::DEST_ENV => File.join(source, "_build") },
        Jekyll::ThemeFlow::PurgeCSS.environment(site)
      )
    end
  end

  def test_config_file_supports_default_and_custom_paths
    Dir.mktmpdir do |source|
      site = Site.new(source, "_build")
      purgecss = Jekyll::ThemeFlow::PurgeCSS

      assert_equal purgecss::DEFAULT_CONFIG, purgecss.config_file(site, {})
      assert_equal File.join(source, "custom.js"),
                   purgecss.config_file(site, "config" => "custom.js")
    end
  end

  def test_enabled_setting_defaults_to_current_environment
    purgecss = Jekyll::ThemeFlow::PurgeCSS

    assert_equal Jekyll.env == "production", purgecss.enabled?({})
    assert purgecss.enabled?("enabled" => true)
    refute purgecss.enabled?("enabled" => false)
  end

  def test_run_skips_destination_without_css
    Dir.mktmpdir do |source|
      site = Site.new(source, "_build")
      purgecss = Jekyll::ThemeFlow::PurgeCSS

      assert_nil purgecss.run(site, {})
    end
  end

  def test_custom_destination_and_config_resolve_to_build_paths
    Dir.mktmpdir do |source|
      site = Site.new(source, "_build")
      css_dir = File.join(source, "_build", "assets", "css")
      FileUtils.mkdir_p(css_dir)
      File.write(File.join(css_dir, "app.css"), ".used { color: red; }")
      purgecss = Jekyll::ThemeFlow::PurgeCSS

      assert purgecss.css_ready?(site)
      assert_equal File.join(source, "_build"),
                   purgecss.environment(site).fetch(purgecss::DEST_ENV)
      assert_equal File.join(source, "custom.js"),
                   purgecss.config_file(site, "config" => "custom.js")
    end
  end

  def test_shipped_config_targets_only_css_in_the_output_directory
    skip "Node.js is needed to load the PurgeCSS config" unless
      system("node", "--version", out: File::NULL, err: File::NULL)

    Dir.mktmpdir do |source|
      destination = File.join(source, "custom-output")
      purgecss = Jekyll::ThemeFlow::PurgeCSS
      script = "const c = require(process.argv[1]); " \
               "console.log(JSON.stringify({content:c.content,css:c.css,output:c.output}))"
      output, errors, status = Open3.capture3(
        { purgecss::DEST_ENV => destination },
        "node", "-e", script, purgecss::DEFAULT_CONFIG
      )

      assert status.success?, errors
      paths = JSON.parse(output)
      assert_equal [File.join(destination, "**", "*.html")], paths.fetch("content")
      assert_equal [File.join(destination, "assets", "css", "*.css")], paths.fetch("css")
      assert_equal File.join(destination, "assets", "css"), paths.fetch("output")
    end
  end

  def test_shipped_config_keeps_rules_for_search_results_rendered_by_scripts
    skip "Node.js is needed to load the PurgeCSS config" unless
      system("node", "--version", out: File::NULL, err: File::NULL)

    script = "const c = require(process.argv[1]); " \
             "console.log(JSON.stringify([c.dynamicAttributes, c.safelist.standard]))"
    output, errors, status = Open3.capture3("node", "-e", script, Jekyll::ThemeFlow::PurgeCSS::DEFAULT_CONFIG)

    assert status.success?, errors
    attributes, safelist = JSON.parse(output)
    assert_equal %w[aria-selected aria-hidden data-source], attributes
    assert_empty %w[box title is-4 notification is-info] - safelist
  end

  def test_purge_invokes_cli_in_source_with_custom_destination
    Dir.mktmpdir do |source|
      purgecss = Jekyll::ThemeFlow::PurgeCSS
      bin_dir = File.join(source, "bin")
      FileUtils.mkdir_p(bin_dir)
      executable = File.join(bin_dir, "npx")
      log = File.join(source, "invocation.txt")
      File.write(executable, <<~SH)
        #!/bin/sh
        printf '%s\\n' "$PWD" "$JEKYLL_THEME_FLOW_PURGECSS_DEST" "$@" > "$PURGECSS_TEST_LOG"
      SH
      File.chmod(0o755, executable)
      original_path = ENV.fetch("PATH")
      original_log = ENV.fetch("PURGECSS_TEST_LOG", nil)

      begin
        ENV["PATH"] = "#{bin_dir}#{File::PATH_SEPARATOR}#{original_path}"
        ENV["PURGECSS_TEST_LOG"] = log
        assert purgecss.purge(Site.new(source, "_build"), File.join(source, "custom.js"))
      ensure
        ENV["PATH"] = original_path
        ENV["PURGECSS_TEST_LOG"] = original_log
      end

      invocation = File.readlines(log, chomp: true)
      assert_equal File.realpath(source), File.realpath(invocation.first)
      assert_equal [
        File.join(source, "_build"),
        "--yes", "purgecss@#{purgecss::VERSION}",
        "--config", File.join(source, "custom.js")
      ], invocation.drop(1)
    end
  end

  # No stubbed npx here — PATH genuinely lacks the binary, so the hook's
  # graceful-degradation path is exercised end to end: purge returns
  # falsy, run warns and leaves the CSS file untouched, and
  # fail_on_error turns the same failure into a build abort.
  def test_missing_npx_warns_keeps_css_and_aborts_when_configured
    Dir.mktmpdir do |source|
      empty_bin = File.join(source, "empty-bin")
      FileUtils.mkdir_p(empty_bin)
      css_dir = File.join(source, "_build", "assets", "css")
      FileUtils.mkdir_p(css_dir)
      css = File.join(css_dir, "app.css")
      File.write(css, ".used { color: red; }")
      purgecss = Jekyll::ThemeFlow::PurgeCSS
      site = Site.new(source, "_build")
      original_path = ENV.fetch("PATH")

      begin
        ENV["PATH"] = empty_bin
        refute purgecss.purge(site, File.join(source, "missing.js"))
        purgecss.run(site, {})
        assert_equal ".used { color: red; }", File.read(css)
        assert_raises(SystemExit) do
          purgecss.run(site, { "fail_on_error" => true })
        end
      ensure
        ENV["PATH"] = original_path
      end
    end
  end

  def test_failed_purge_warns_unless_fail_on_error_is_enabled
    purgecss = Jekyll::ThemeFlow::PurgeCSS
    warnings = []
    logger = Object.new
    logger.define_singleton_method(:warn) { |tag, message| warnings << [tag, message] }

    purgecss.log_result(false, false, logger: logger)
    expected = ["PurgeCSS:", "purgecss failed (is npx available?); keeping unpurged CSS"]
    assert_equal [expected], warnings
    error = assert_raises(SystemExit) { purgecss.log_result(false, true) }
    assert_equal 1, error.status
  end
end
