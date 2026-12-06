# frozen_string_literal: true

# Runs PurgeCSS over the written site output to strip unused Bulma CSS.
# Registered at post_write priority 15 so it runs before Fingerprint Flow
# (priority 12) rewrites asset URLs and before Compress Flow (priority 10)
# writes .br/.zst/.gz sidecars — those must compress the purged bytes.
#
# Requires Node.js/npm; npx installs the pinned PurgeCSS CLI version below.
#
# Config (_config.yml):
#   purgecss:
#     enabled: true               # default: Jekyll.env == "production"
#     fail_on_error: true         # default: false (warn + keep unpurged CSS)
#     config: my.config.js        # default: the gem-shipped purgecss.config.js
module Jekyll
  module ThemeFlow
    module PurgeCSS
      VERSION = "6.0.0"
      DEST_ENV = "JEKYLL_THEME_FLOW_PURGECSS_DEST"
      DEFAULT_CONFIG = File.expand_path("../../../purgecss.config.js", __dir__)

      def self.command(config_file)
        ["npx", "--yes", "purgecss@#{VERSION}", "--config", config_file]
      end

      def self.enabled?(config)
        config.fetch("enabled") { Jekyll.env == "production" }
      end

      def self.environment(site)
        { DEST_ENV => File.expand_path(site.dest, site.source) }
      end

      def self.run(site, config)
        return unless css_ready?(site)

        config_file = config_file(site, config)
        log_result(purge(site, config_file), config["fail_on_error"])
      end

      def self.css_ready?(site)
        destination = File.expand_path(site.dest, site.source)
        css_dir = File.join(destination, "assets", "css")
        Dir.exist?(css_dir) && Dir.glob(File.join(css_dir, "*.css")).any?
      end

      def self.config_file(site, config)
        return DEFAULT_CONFIG unless config["config"]

        File.expand_path(config["config"].to_s, site.source)
      end

      def self.purge(site, config_file)
        system(
          environment(site),
          *command(config_file),
          chdir: site.source,
          exception: false
        )
      end

      def self.log_result(success, fail_on_error, logger: Jekyll.logger)
        if success
          logger.info "PurgeCSS:", "stripped unused CSS in assets/css"
          return
        end

        message = "purgecss failed (is npx available?); keeping unpurged CSS"
        if fail_on_error
          logger.abort_with "PurgeCSS:", message
        else
          logger.warn "PurgeCSS:", message
        end
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_write, priority: 15 do |site|
  cfg = site.config["purgecss"] || {}
  next unless Jekyll::ThemeFlow::PurgeCSS.enabled?(cfg)

  Jekyll::ThemeFlow::PurgeCSS.run(site, cfg)
end
