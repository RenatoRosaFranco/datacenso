class SolutionsController < ApplicationController
  def show
    @key, @solution = helpers.solutions.find { |_, solution| solution[:slug] == params[:slug] }
    raise ActionController::RoutingError, "Unknown solution" unless @solution
  end
end
