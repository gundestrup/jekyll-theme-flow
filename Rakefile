# frozen_string_literal: true

require "rake/testtask"
require "rubocop/rake_task"
require "bundler/audit/task"
require "bundler/gem_tasks"
require "rubygems/package"
require "yaml"

Rake::TestTask.new(:test) do |t|
  t.libs = %w[lib test]
  t.pattern = "test/**/*_test.rb"
end
RuboCop::RakeTask.new
Bundler::Audit::Task.new

GEMSPEC = "jekyll-theme-flow.gemspec"
VERSION_FILE = File.expand_path("lib/jekyll/theme_flow/version.rb", __dir__)
DEMO_CONFIG = "_config.yml,_config_demo.yml"

namespace :version do
  task :show do
    puts Gem::Specification.load(GEMSPEC).version
  end

  task :check do
    version = Gem::Specification.load(GEMSPEC).version.to_s
    changelog = File.read("CHANGELOG.md")
    abort "Missing changelog entry for #{version}" unless changelog.include?("## [#{version}]")
  end

  task :check_changelog do
    version = Gem::Specification.load(GEMSPEC).version.to_s
    abort "Add a dated changelog entry for #{version}" unless
      File.read("CHANGELOG.md").match?(/^## \[#{Regexp.escape(version)}\] - \d{4}-\d{2}-\d{2}$/)
  end
end

task "version:bump", [:part] do |_task, args|
  part = args[:part].to_s
  abort "Use patch, minor or major" unless %w[patch minor major].include?(part)

  current = Gem::Specification.load(GEMSPEC).version.segments
  index = { "major" => 0, "minor" => 1, "patch" => 2 }.fetch(part)
  current.fill(0, current.length...3)
  current[index] += 1
  current.fill(0, (index + 1)...current.length)
  next_version = current.join(".")
  content = File.read(VERSION_FILE)
  content = content.sub(/VERSION = "[^"]+"/, "VERSION = \"#{next_version}\"")
  File.write(VERSION_FILE, content)
  sh "bundle", "lock" unless ENV["SKIP_LOCK"]
  puts "Bumped to #{next_version}; add a CHANGELOG.md entry"
end

task :package do
  spec = Gem::Specification.load(GEMSPEC)
  file = Gem::Package.build(spec)
  contents = Gem::Package.new(file).contents
  required = %w[LICENSE.txt README.md CHANGELOG.md lib/jekyll-theme-flow.rb
                _layouts/default.html _layouts/search.html _layouts/blog.html
                _layouts/archive.html _layouts/archive-index.html _includes/archive_versions.html
                _includes/search_slot.html _includes/title_heading.html _includes/post_list.html
                _includes/lcars_enabled.html _includes/lcars_header.html
                _includes/sidebar_lcars.html
                _layouts/portfolio.html _includes/shells/portfolio.html
                _includes/portfolio/navbar.html _includes/portfolio/hero.html
                lib/jekyll/theme_flow/purgecss.rb purgecss.config.js
                lib/jekyll/theme_flow/unused_assets.rb
                _data/flow_texts/en.yml _data/flow_texts/da.yml _includes/flow_date.html
                _sass/flow.scss assets/css/theme.scss _config.yml
                assets/css/lcars.css assets/css/lcars-skin.css
                assets/fonts/antonio-400-700.woff2 assets/js/alpine.min.js]
  abort "Gem missing: #{(required - contents).join(', ')}" unless (required - contents).empty?
  demo_pages = contents.grep(/\.md\z/) - %w[README.md CHANGELOG.md]
  abort "Demo pages must not ship in a theme gem: #{demo_pages.join(', ')}" unless demo_pages.empty?
  # Jekyll merges a theme's _config.yml into every consumer site.
  site_keys = YAML.safe_load_file("_config.yml").keys & %w[title description url baseurl plugins]
  abort "Site settings in the theme's _config.yml: #{site_keys.join(', ')}" unless site_keys.empty?
end

task :semgrep do
  # Scan the repo root: semgrep limits itself to git-tracked files anyway,
  # and explicit dirs turn into hard "invalid scanning root" errors if a
  # directory is ever renamed or removed.
  sh "semgrep", "scan", "--config", ".semgrep.yml", "--error", "--metrics", "off", "."
end

task quick: %i[rubocop test]
task ci: %i[rubocop bundle:audit semgrep test version:check package]
task "version:pre_release" => %i[ci version:check_changelog]

desc "Build the demo site"
task :demo_build do
  sh "bundle exec jekyll build --config #{DEMO_CONFIG}"
end

desc "Serve the demo site"
task :serve do
  sh "bundle exec jekyll serve --config #{DEMO_CONFIG}"
end

task default: :quick

desc "Generate docs/assets demo captures (needs Chrome, ffmpeg, img2webp)"
task "docs:demo" do
  sh "scripts/docs-demo.sh"
end

desc "Generate docs/assets layout gallery screenshots (needs Chrome)"
task "docs:layouts" do
  sh "scripts/docs-layouts.sh"
end
