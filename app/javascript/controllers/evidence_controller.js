import { Controller } from "@hotwired/stimulus"

// Links each extracted field to its excerpt: brings the right page to the front,
// opens the field's origin and draws the trace between the two.
export default class extends Controller {
  static targets = [ "excerpt", "field", "detail", "sheet", "trace" ]
  static values = { selected: String }

  connect() {
    this.reducedMotion = matchMedia("(prefers-reduced-motion: reduce)").matches
    this.resizeObserver = new ResizeObserver(() => { if (!this.timer) this.draw() })
    this.resizeObserver.observe(this.element)
  }

  disconnect() {
    this.resizeObserver.disconnect()
    clearTimeout(this.timer)
  }

  select({ currentTarget }) {
    this.selectedValue = currentTarget.dataset.field
    const matches = element => element.dataset.field === this.selectedValue
    this.excerptTargets.forEach(excerpt => excerpt.toggleAttribute("data-selected", matches(excerpt)))
    this.fieldTargets.forEach(field => field.setAttribute("aria-expanded", matches(field)))
    this.detailTargets.forEach(detail => { detail.hidden = !matches(detail) })

    const turned = this.bringToFront(this.excerptTargets.find(matches).closest(".sheet"))
    this.traceTarget.toggleAttribute("data-hidden", true)
    clearTimeout(this.timer)
    this.timer = setTimeout(() => {
      this.timer = null
      this.draw()
      this.traceTarget.toggleAttribute("data-hidden", false)
      if (this.reducedMotion) return
      this.traceTarget.querySelector("path").animate([ { strokeDashoffset: 1 }, { strokeDashoffset: 0 } ], { duration: 420, easing: "ease-out" })
    }, turned && !this.reducedMotion ? 360 : 0)
  }

  bringToFront(sheet) {
    const depth = Number(sheet.dataset.depth)
    if (depth === 0) return false
    this.sheetTargets.forEach(other => {
      const current = Number(other.dataset.depth)
      if (other === sheet) other.dataset.depth = 0
      else if (current < depth) other.dataset.depth = current + 1
    })
    return true
  }

  draw() {
    const box = this.element.getBoundingClientRect()
    const find = targets => targets.find(target => target.dataset.field === this.selectedValue)
    const excerpt = find(this.excerptTargets)
    const rects = excerpt.getClientRects()
    const from = rects[rects.length - 1]
    const to = find(this.fieldTargets).getBoundingClientRect()
    const x1 = from.right - box.left
    const y1 = from.bottom - box.top
    const x2 = to.left - box.left - 14
    const y2 = to.top + to.height / 2 - box.top
    const edge = excerpt.closest(".sheet").getBoundingClientRect().right - box.left
    const middle = (edge + x2) / 2
    // Runs under the line of text to the page edge, then curves to the field.
    this.traceTarget.querySelector("path").setAttribute("d", `M${x1} ${y1}H${edge}C${middle} ${y1} ${middle} ${y2} ${x2} ${y2}`)
    const end = this.traceTarget.querySelector("circle")
    end.setAttribute("cx", x2)
    end.setAttribute("cy", y2)
  }
}
