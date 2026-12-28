# frozen_string_literal: true

class Plan < ApplicationRecord
  def self.modalities
    %w[ inicial pro ].freeze
  end

  def self.periods
    %w[ monthly quarterly semiannual annual ].freeze
  end

  def self.for_catalog
    where(modality: modalities, period: periods).index_by { |plan| [ plan.modality, plan.period ] }
  end
end
