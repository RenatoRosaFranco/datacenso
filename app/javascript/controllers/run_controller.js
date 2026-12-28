import { Controller } from "@hotwired/stimulus"

// Plays a finite execution demo. The server renders the finished state, so the
// content is complete without JavaScript and with reduced motion. Each item
// declares when it starts and ends (ms); its final state comes from data-state.
export default class extends Controller {
  static targets = [ "item", "done", "evidence", "replay", "playhead" ]
  static values = { pending: String, running: String }

  connect() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.finals = new Map(this.itemTargets.map(item => {
      const label = item.querySelector("[data-run-label]")
      return [ item, { state: item.dataset.state, label, text: label?.textContent } ]
    }))
    this.replayTargets.forEach(button => { button.hidden = false })
    this.observer = new IntersectionObserver(([ entry ]) => { if (entry.isIntersecting) this.play() }, { threshold: 0.2 })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
    this.finish()
  }

  play() {
    this.observer.disconnect()
    cancelAnimationFrame(this.frame)
    const startedAt = performance.now()
    const duration = Math.max(...this.itemTargets.map(item => Number(item.dataset.end)))
    const tick = now => {
      this.render(now - startedAt)
      if (now - startedAt < duration) this.frame = requestAnimationFrame(tick)
    }
    tick(startedAt)
  }

  replay() {
    this.play()
  }

  finish() {
    cancelAnimationFrame(this.frame)
    if (this.finals) this.render(Infinity)
  }

  render(elapsed) {
    let done = 0
    let evidence = 0
    for (const [ item, final ] of this.finals) {
      const finished = elapsed >= Number(item.dataset.end)
      const state = finished ? final.state : elapsed >= Number(item.dataset.start) ? "running" : "pending"
      if (finished && item.dataset.evidence) {
        done += 1
        evidence += Number(item.dataset.evidence)
      }
      if (item.dataset.state === state) continue
      item.dataset.state = state
      if (final.label) final.label.textContent = finished ? final.text : this[`${state}Value`]
    }
    this.doneTargets.forEach(element => { element.textContent = done })
    this.playheadTargets.forEach(element => {
      const progress = Math.min(elapsed / Number(element.dataset.end), 1)
      element.style.transform = `translateX(${(progress - 1) * 100}%)`
      element.style.opacity = progress < 1 ? 1 : 0
    })
    this.evidenceTargets.forEach(element => { element.textContent = evidence })
  }
}
