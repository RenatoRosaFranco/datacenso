# frozen_string_literal: true

module Overcommit::Hook::CommitMsg
  # Ensures commit messages follow Conventional Commits used with GitHub Flow.
  class ConventionalCommit < Base
    TYPES = %w[ feat fix docs style refactor perf test chore ci build ].freeze
    SUBJECT_PATTERN = /\A(?:#{TYPES.join("|")})(?:\([a-z0-9._\/-]+\))?: [a-z0-9].*\z/
    SPECIAL_SUBJECT = /\A(?:Merge |Revert |fixup! |squash! )/

    def run
      return :pass if empty_message?

      subject = commit_message_lines.first.to_s.chomp
      return :pass if subject.match?(SPECIAL_SUBJECT)

      errors = []
      errors << subject_error unless subject.match?(SUBJECT_PATTERN)
      errors << "Keep the subject at #{max_subject_width} characters or fewer" if subject.length > max_subject_width
      errors.concat(body_errors)

      return :pass if errors.empty?

      [ :fail, errors.join("\n") ]
    end

    private
      def subject_error
        "Use a conventional subject: type: short description " \
          "(example: feat: add the pricing section)"
      end

      def body_errors
        body = commit_message_lines.drop(1)
        return [] if body.all? { |line| line.strip.empty? }

        errors = []
        errors << "Separate the subject from the body with a blank line" unless body.first.to_s.strip.empty?
        body.each_with_index do |line, index|
          next if line.chomp.length <= max_body_width

          errors << "Body line #{index + 2} is longer than #{max_body_width} characters"
        end
        errors
      end

      def max_subject_width
        config["max_subject_width"] || 72
      end

      def max_body_width
        config["max_body_width"] || 72
      end
  end
end
