module Fastlane
  module Actions
    # Generates the Xcode project/workspace for a Tuist-based app. Mirror of the
    # `xcodegen` action so lanes can support either project generator.
    class TuistAction < Action
      def self.run(params)
        binary_path = params[:tuist_path] || `which tuist`.strip
        binary_path = 'tuist' if binary_path.empty?

        # Fetch SPM/Tuist dependencies first when asked (parity with `tuist install`).
        Actions.sh("#{binary_path.shellescape} install") if params[:install_dependencies]

        env = params[:build_number].nil? ? '' : "#{params[:build_number_env_var]}=#{params[:build_number].to_s.shellescape} "
        Actions.sh("#{env}#{binary_path.shellescape} generate --no-open")
      end

      def self.description
        'Generates the Xcode project for a Tuist-based app'
      end

      def self.authors
        ['evandcoleman']
      end

      def self.is_supported?(platform)
        %i[ios mac tvos].include?(platform)
      end

      def self.available_options
        [
          FastlaneCore::ConfigItem.new(
            key: :tuist_path,
            env_name: 'TUIST_PATH',
            description: 'Path to the tuist binary (defaults to the one on PATH)',
            optional: true
          ),
          FastlaneCore::ConfigItem.new(
            key: :install_dependencies,
            description: 'Run `tuist install` (fetch SPM deps) before generating',
            optional: true,
            default_value: false,
            type: Boolean
          ),
          FastlaneCore::ConfigItem.new(
            key: :build_number,
            description: 'Build number to bake into the generated project via an env var',
            optional: true
          ),
          FastlaneCore::ConfigItem.new(
            key: :build_number_env_var,
            description: 'Env var name the Tuist manifest reads the build number from',
            optional: true,
            default_value: 'TUIST_BUILD_NUMBER'
          )
        ]
      end
    end
  end
end
