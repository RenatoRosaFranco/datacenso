class Layout::MegaMenu::Component < ApplicationComponent
  def initialize(id:, label:, css: nil, icon: nil, aria_label: nil)
    @id = id
    @label = label
    @css = css
    @icon = icon
    @aria_label = aria_label
  end
end
