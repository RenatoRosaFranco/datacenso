import { Controller } from "@hotwired/stimulus"

// Moves the record marks along the curves: left marks travel right, right marks travel left.
// The server renders the resting positions, used without JavaScript and with reduced motion.
export default class extends Controller {
  static targets = [ "lane", "mark" ]

  connect() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.lanes = new Map(this.laneTargets.map(lane => [ lane.dataset.lane, lane ]))
    this.marks = this.markTargets.map((mark, index) => ({
      mark,
      lane: this.lanes.get(mark.dataset.lane),
      side: mark.dataset.side,
      width: Number(mark.getAttribute("width")),
      offset: (index % 7) / 7
    }))
    this.running = false
    this.observer = new IntersectionObserver(([ entry ]) => {
      entry.isIntersecting ? this.play() : this.stop()
    }, { threshold: 0.2 })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
    this.stop()
  }

  play() {
    if (this.running) return

    this.marks.forEach(item => { item.length = item.lane.getTotalLength() })
    this.running = true
    this.startedAt = performance.now()
    const tick = now => {
      if (!this.running) return
      this.render(now)
      this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  stop() {
    this.running = false
    cancelAnimationFrame(this.frame)
  }

  render(now) {
    const duration = 9000
    for (const item of this.marks) {
      const t = ((now - this.startedAt) / duration + item.offset) % 1
      const progress = item.side === "left" ? t * 0.34 : 1 - t * 0.34
      const point = item.lane.getPointAtLength(progress * item.length)
      const fadeIn = t < 0.08 ? t / 0.08 : 1
      const fadeOut = item.side === "left"
        ? Math.min(1, Math.max(0, (470 - point.x) / 80))
        : Math.min(1, Math.max(0, (point.x - 970) / 80))
      item.mark.setAttribute("x", point.x - item.width / 2)
      item.mark.setAttribute("y", point.y - 2.5)
      item.mark.style.opacity = Math.min(fadeIn, fadeOut)
    }
  }
}
