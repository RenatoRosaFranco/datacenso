# frozen_string_literal: true

require "rails_helper"

RSpec.describe SasscStylesheets do
  let(:source) { described_class.source_root.join("sassc_probe.scss") }
  let(:partial) { described_class.source_root.join("_sassc_probe_tokens.scss") }
  let(:output) { described_class.output_root.join("sassc_probe.css") }

  after do
    FileUtils.rm_f(source)
    FileUtils.rm_f(partial)
    described_class.compile
  end

  it "compiles an SCSS entrypoint into CSS for Propshaft" do
    File.write(partial, "$probe: #315ce8;\n")
    File.write(source, "@import \"sassc_probe_tokens\";\n.sassc-probe { color: $probe; a { color: darken($probe, 8%); } }\n")

    described_class.compile

    css = File.read(output)
    expect(css).to include(".sassc-probe")
    expect(css).to include("#315ce8")
    expect(Rails.application.assets.load_path.find("sassc_probe.css")).to be_present
  end
end
