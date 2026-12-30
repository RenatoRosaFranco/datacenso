# frozen_string_literal: true

namespace :sassc do
  desc "Compile SCSS files into app/assets/builds"
  task build: :environment do
    SasscStylesheets.compile
  end
end

if Rake::Task.task_defined?("assets:precompile")
  Rake::Task["assets:precompile"].enhance([ "sassc:build" ])
end
