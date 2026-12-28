class ProductsController < ApplicationController
  def show
    @key, @product = helpers.products.find { |_, product| product[:slug] == params[:slug] }
    raise ActionController::RoutingError, "Unknown product" unless @product
  end
end
