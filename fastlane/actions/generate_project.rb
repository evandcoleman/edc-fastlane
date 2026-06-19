module Fastlane
  module Actions
    # Generates the Xcode project using whichever generator the app uses.
    # Detects Tuist (Project.swift / Tuist dir) vs XcodeGen (project.yml) so the
    # shared lanes work for both kinds of app without per-app branching.
    class GenerateProjectAction < Action
      def self.run(params)
        if tuist?
          other_action.tuist(
            install_dependencies: params[:install_dependencies],
            build_number: params[:build_number]
          )
        elsif xcodegen?
          other_action.xcodegen
        else
          UI.user_error!('No project generator found: expected a Tuist manifest (Project.swift) or an XcodeGen spec (project.yml).')
        end
      end

      def self.tuist?
        File.exist?('Project.swift') || File.exist?('Workspace.swift') || Dir.exist?('Tuist')
      end

      def self.xcodegen?
        File.exist?('project.yml')
      end

      def self.description
        'Generates the Xcode project via Tuist or XcodeGen, whichever the app uses'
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
            key: :install_dependencies,
            description: 'For Tuist, run `tuist install` before generating',
            optional: true,
            default_value: false,
            type: Boolean
          ),
          FastlaneCore::ConfigItem.new(
            key: :build_number,
            description: 'For Tuist, the build number to bake in via the manifest env var',
            optional: true
          )
        ]
      end
    end
  end
end
