# frozen_string_literal: true

module Overcommit::Hook::PrePush
  # Ensures pushed topic branches follow the GitHub Flow naming convention.
  class BranchName < Base
    DEFAULT_PATTERN = %r{\A(?:dependabot/.+|(?:feat|fix|docs|style|refactor|perf|test|chore|ci|build)/[a-z0-9]+(?:-[a-z0-9]+)*)\z}

    def run
      invalid = pushed_branches.reject { |branch| allowed_branch?(branch) }
      return :pass if invalid.empty?

      [ :fail, invalid.map { |branch| failure_message(branch) }.join("\n") ]
    end

    private
      def pushed_branches
        pushed_refs.filter_map do |pushed_ref|
          pushed_ref.remote_ref[%r{\Arefs/heads/(.*)\z}, 1]
        end.uniq
      end

      def allowed_branch?(branch)
        %w[ main master ].include?(branch) || branch.match?(pattern)
      end

      def pattern
        configured = config["pattern"].to_s
        Regexp.new(configured.empty? ? DEFAULT_PATTERN : configured)
      end

      def failure_message(branch)
        "Branch '#{branch}' must follow GitHub Flow: type/short-description " \
          "(example: feat/add-pricing-section)"
      end
  end
end
