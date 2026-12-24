# frozen_string_literal: true

module Jekyll
  module ThemeFlow
    # Keeps files for switched-off features out of the built site: the LCARS
    # skin's CSS and font, and jekyll-client-search's index and scripts (that
    # gem is on by default as soon as it is loaded, and the theme loads it).
    module UnusedAssets
      LCARS = %w[/assets/css/lcars.css /assets/css/lcars-skin.css
                 /assets/fonts/antonio-400-700.woff2].freeze

      # Only a site without any `client_search:` settings counts as "off".
      # Drops the generator rather than changing site.config, because Jekyll
      # empties its cache when the config changes after the site is created.
      def self.drop_search(site)
        return if site.config.key?("client_search")

        site.generators.delete_if do |generator|
          defined?(Jekyll::ClientSearch::Generator) &&
            generator.instance_of?(Jekyll::ClientSearch::Generator)
        end
      end

      # A site's own file at the same path is kept.
      def self.drop_lcars(site)
        flow = site.config["flow"] || {}
        return if site.theme.nil? || (flow["lcars"] && flow["theme"] != "light")

        site.static_files.reject! do |file|
          LCARS.include?(file.relative_path) && file.path.start_with?("#{site.theme.root}/")
        end
      end
    end
  end
end

Jekyll::Hooks.register(:site, :after_init) { |site| Jekyll::ThemeFlow::UnusedAssets.drop_search(site) }
Jekyll::Hooks.register(:site, :post_read) { |site| Jekyll::ThemeFlow::UnusedAssets.drop_lcars(site) }
