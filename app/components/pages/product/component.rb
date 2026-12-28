class Pages::Product::Component < ApplicationComponent
  def initialize(key:, product:)
    @key = key
    @product = product
  end
end
