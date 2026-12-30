# frozen_string_literal: true

Rails.application.config.to_prepare do
  SasscStylesheets.compile_if_stale if Rails.env.local?
end
