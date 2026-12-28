class DemoRequests::Field::Component < ApplicationComponent
  def initialize(form:, name:, as: :text_field, optional: false, choices: nil, prompt: nil, **html)
    @form = form
    @name = name
    @as = as
    @optional = optional
    @choices = choices
    @prompt = prompt
    @html = html
  end

  def error
    @form.object.errors[@name].first
  end

  def input_options
    error ? @html.merge("aria-invalid": true, "aria-describedby": "#{@name}-error") : @html
  end
end
