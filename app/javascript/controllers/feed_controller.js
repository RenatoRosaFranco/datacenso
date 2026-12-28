import { Controller } from "@hotwired/stimulus"

// Risk curve: draws once when it enters the screen, selects events and filters them
// by relevance and follow-up status.
export default class extends Controller {
  static targets = [ "event", "detail", "line", "level", "status", "count", "empty" ]
  static values = { index: Number, one: String, other: String }

  connect() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return
    this.observer = new IntersectionObserver(([ entry ]) => {
      if (!entry.isIntersecting) return
      this.observer.disconnect()
      this.reveal()
    }, { threshold: 0.4 })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  reveal() {
    const duration = 1800
    this.lineTarget.animate([ { clipPath: "inset(-10px 100% -10px 0)" }, { clipPath: "inset(-10px 0 -10px 0)" } ], { duration, easing: "linear" })
    this.eventTargets.forEach((event, index) => {
      event.animate([ { opacity: 0 }, { opacity: 1 } ], { duration: 250, delay: duration * (index + 0.5) / this.eventTargets.length, fill: "backwards" })
    })
  }

  select({ currentTarget }) {
    this.show(Number(currentTarget.dataset.index))
  }

  previous() {
    this.step(-1)
  }

  next() {
    this.step(1)
  }

  step(direction) {
    const visible = this.visibleEvents
    if (visible.length === 0) return
    const position = visible.findIndex(event => Number(event.dataset.index) === this.indexValue)
    this.show(Number(visible[(position + direction + visible.length) % visible.length].dataset.index))
  }

  level({ currentTarget }) {
    this.press(currentTarget.dataset.level)
    this.filter()
  }

  clear() {
    this.press("")
    this.statusTarget.value = ""
    this.filter()
    this.levelTargets[0].focus()
  }

  press(level) {
    this.levelTargets.forEach(button => button.setAttribute("aria-pressed", button.dataset.level === level))
  }

  filter() {
    const { level } = this.levelTargets.find(button => button.getAttribute("aria-pressed") === "true").dataset
    const status = this.statusTarget.value
    this.eventTargets.forEach(event => {
      event.hidden = Boolean((level && event.dataset.level !== level) || (status && event.dataset.status !== status))
    })
    const visible = this.visibleEvents
    this.countTarget.textContent = (visible.length === 1 ? this.oneValue : this.otherValue).replace("%{count}", visible.length)
    this.emptyTarget.hidden = visible.length > 0
    if (visible.length === 0) this.show(-1)
    else if (!visible.some(event => Number(event.dataset.index) === this.indexValue)) this.show(Number(visible.at(-1).dataset.index))
  }

  show(index) {
    this.indexValue = index
    this.eventTargets.forEach(event => event.setAttribute("aria-pressed", Number(event.dataset.index) === index))
    this.detailTargets.forEach((detail, position) => { detail.hidden = position !== index })
  }

  get visibleEvents() {
    return this.eventTargets.filter(event => !event.hidden)
  }
}
