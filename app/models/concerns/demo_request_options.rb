# frozen_string_literal: true

module DemoRequestOptions
  def self.intents
    %w[ demo specialist ].freeze
  end

  def self.segments
    %w[ fintechs banks marketplaces fidcs b2b suppliers payments insurers other ].freeze
  end
end
