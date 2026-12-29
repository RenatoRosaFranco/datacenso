class Ui::Logo::Component < ApplicationComponent
  def initialize(show_suffix: false)
    @show_suffix = show_suffix
  end
end
