class Pages::Solution::Component < ApplicationComponent
  def initialize(key:, solution:)
    @key = key
    @solution = solution
  end
end
