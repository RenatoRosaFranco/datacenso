module UiHelper
  ICON_ROOT = Rails.root.join("app/assets/images/icons")
  ICONS = Hash.new do |cache, name|
    cache[name] = ICON_ROOT.join("#{name}.svg").read[/<svg.*?>(.*)<\/svg>/m, 1].squish.html_safe
  end

  CODE_TOKENS = /(?<key>"[\w-]+"(?=\s*:))|(?<string>"""|"[^"\n]*"|'[^'\n]*'|`[^`]*`)|(?<word>\b(?:curl(?:_init|_setopt_array|_exec)?|json_(?:encode|decode)|require|import|from|const|await|new|var|true|false|True|False|print|puts|do|end)\b)/

  # Inlines a Lucide icon. Decorative by design: pair it with visible text or an aria-label.
  def icon(name, size: 16, css: nil)
    tag.svg(ICONS[name], class: [ "icon", css ], width: size, height: size, viewBox: "0 0 24 24", fill: "none",
      stroke: "currentColor", "stroke-width": 1.75, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": true)
  end

  # Verification state mark. CSS swaps between ring, spinner and final icon based on data-state.
  def state_mark
    tag.span(safe_join([ icon("check", size: 12, css: "state-ok"), icon("circle-alert", size: 16, css: "state-alert") ]),
      class: "state-mark", "aria-hidden": true)
  end

  # Attributes for an element driven by the "run" Stimulus controller.
  def run_item(state, start, finish = start, evidence: nil)
    { data: { run_target: "item", state: state, start: start, end: finish, evidence: evidence } }
  end

  def highlight_code(source)
    output = +""
    position = 0
    while (match = CODE_TOKENS.match(source, position))
      output << ERB::Util.html_escape(source[position...match.begin(0)])
      type = match.names.find { |name| match[name] }
      output << tag.span(match[0], class: "tok-#{type}")
      position = match.end(0)
    end
    (output << ERB::Util.html_escape(source[position..])).html_safe
  end

  # Vertical bezier between two [x, y] points, and the position of a label along it.
  def curve_path(from, to)
    middle = (from[1] + to[1]) / 2.0
    "M#{from.join(" ")}C#{from[0]} #{middle} #{to[0]} #{middle} #{to.join(" ")}"
  end

  # Faint field of data records, the site's background motif. Deterministic so pages stay cacheable.
  def record_field(columns:, rows:, seed:, step: [ 56, 40 ])
    random = Random.new(seed)
    marks = Array.new(columns * rows) do |index|
      next if random.rand > 0.42
      width = [ 10, 18, 28 ].sample(random: random)
      tag.rect(x: index % columns * step[0] + random.rand(0..16), y: index / columns * step[1] + 18, width: width, height: 3, class: ("is-lit" if random.rand < 0.12))
    end
    tag.svg(safe_join(marks.compact), class: "record-field", viewBox: "0 0 #{columns * step[0]} #{rows * step[1]}", preserveAspectRatio: "xMidYMid slice", "aria-hidden": true)
  end

  # Curved connectors fanning out from one node to `count` evenly spaced rows.
  def fan_paths(count, reverse: false)
    Array.new(count) do |index|
      y = index * 20 + 10
      middle = count * 10
      reverse ? "M0 #{y} C50 #{y} 50 #{middle} 100 #{middle}" : "M0 #{middle} C50 #{middle} 50 #{y} 100 #{y}"
    end
  end
end
