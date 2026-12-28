class Ui::Heading::Component < ApplicationComponent
  def initialize(title:, lead:, id:, css: nil)
    @title = title
    @lead = lead
    @id = id
    @css = css
  end
end
