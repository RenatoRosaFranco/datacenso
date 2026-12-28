class Ui::Logo::Component < ApplicationComponent
  def initialize(show_suffix: true)
    @show_suffix = show_suffix
  end
end
