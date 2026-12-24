# frozen_string_literal: true

require "jekyll"
require "jekyll-seo-tag"
require "jekyll-sitemap"
require "jekyll/theme_flow/nav_generator"
require "jekyll/theme_flow/purgecss"
require "jekyll/theme_flow/unused_assets"
require "jekyll/theme_flow/version"

# Plugin side of the theme. Layouts/includes work via
# `theme: jekyll-theme-flow` alone; this file is only evaluated when the
# gem is required as a plugin (`plugins:` list or :jekyll_plugins
# Bundler group). The require above runs during Site#setup — early
# enough for the sitemap generator to be instantiated — so sitemap.xml
# works out of the box, and archive pages stay out of it via the hook
# below. Both switches are disable-able:
#
#   flow.sitemap: false                  - drop the sitemap generator
#   flow.archive.sitemap_exclude: false  - keep archived pages in sitemap.xml
#
# It also defaults `sass.quiet_deps` (hides deprecation noise from vendored
# Bulma). The default lives in the theme's _config.yml; the hook below only
# covers sites that set `ignore_theme_config: true`.

Jekyll::Hooks.register :site, :after_init do |site|
  sass = (site.config["sass"] ||= {})
  sass["quiet_deps"] = true unless sass.key?("quiet_deps")

  flow = site.config["flow"] || {}
  if flow["lcars"]
    if flow["theme"] == "light"
      Jekyll.logger.warn "ThemeFlow:", "flow.lcars is on but flow.theme is 'light' — " \
                                       "the LCARS skin is disabled (light opts out)"
    elsif flow["layout"] && flow["layout"] != "sidebar-left"
      Jekyll.logger.warn "ThemeFlow:", "flow.lcars auto-selects the sidebar-left shell — " \
                                       "ignoring flow.layout '#{flow['layout']}'"
    end
  end

  next unless site.config.dig("flow", "sitemap") == false

  site.generators.delete_if do |generator|
    defined?(Jekyll::JekyllSitemap) && generator.instance_of?(Jekyll::JekyllSitemap)
  end
end

# One pass over every renderable container — `layout: archive` works on
# pages, posts and collection documents alike. Runs at :post_read
# because Document#post_init fires before front matter is merged into
# `data`, while generators (jekyll-sitemap) run right after this.
Jekyll::Hooks.register :site, :post_read do |site|
  next if site.config.dig("flow", "archive", "sitemap_exclude") == false

  (site.pages + site.documents).each do |piece|
    next unless piece.data["layout"] == "archive"

    piece.data["sitemap"] = false
    piece.data["noindex"] = true
  end
end
