import { Controller } from "@hotwired/stimulus"

// Collapses a panel that is open without JavaScript. Opens by itself when the URL hash points to it.
export default class extends Controller {
  static targets = [ "button", "panel" ]

  connect() {
    this.onHash = () => { if (location.hash === `#${this.panelTarget.id}`) this.reveal() }
    addEventListener("hashchange", this.onHash)
    this.set(false)
    this.onHash()
  }

  disconnect() {
    removeEventListener("hashchange", this.onHash)
  }

  toggle() {
    if (this.panelTarget.hidden) this.reveal()
    else this.set(false)
  }

  reveal() {
    this.set(true)
    this.panelTarget.scrollIntoView({ block: "center" })
    this.panelTarget.focus({ preventScroll: true })
  }

  set(open) {
    this.panelTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", open)
    this.buttonTarget.textContent = open ? this.buttonTarget.dataset.openLabel : this.buttonTarget.dataset.closedLabel
  }
}
