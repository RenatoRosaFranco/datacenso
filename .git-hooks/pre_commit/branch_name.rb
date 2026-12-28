# frozen_string_literal: true

module Overcommit::Hook::PreCommit
  # Ensures topic branches follow the GitHub Flow naming convention.
  class BranchName < Base
    DEFAULT_PATTERN = %r{\A(?:dependabot/.+|(?:feat|fix|docs|style|refactor|perf|test|chore|ci|build)/[a-z0-9]+(?:-[a-z0-9]+)*)\z}

    def run
      branch = current_branch
      return :pass if branch.empty? || branch == "HEAD"
      return :pass if branch.match?(pattern)

      [ :fail, failure_message(branch) ]
    end

    private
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
