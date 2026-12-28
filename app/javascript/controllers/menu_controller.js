import { Controller } from "@hotwired/stimulus"

// Disclosure navigation: buttons with aria-expanded, opened by click, keyboard or mouse hover.
export default class extends Controller {
  static targets = [ "item", "mobileButton", "mobilePanel" ]

  connect() {
    this.desktop = matchMedia("(min-width: 1080px)")
    this.onResize = () => this.closeMobile()
    this.desktop.addEventListener("change", this.onResize)
    this.scroll()
  }

  scroll() {
    this.element.toggleAttribute("data-scrolled", scrollY > 12)
  }

  disconnect() {
    clearTimeout(this.timer)
    this.desktop.removeEventListener("change", this.onResize)
    this.close()
    this.closeMobile()
  }

  toggle({ currentTarget }) {
    clearTimeout(this.timer)
    const item = currentTarget.closest("li")
    // A click right after hover opened the menu should keep it open.
    if (this.isOpen(item) && !(performance.now() - this.hoveredAt < 400)) this.close()
    else this.open(item)
  }

  hover(event) {
    if (event.pointerType !== "mouse") return
    const item = event.currentTarget
    clearTimeout(this.timer)
    if (this.isOpen(item)) return
    this.timer = setTimeout(() => { this.hoveredAt = performance.now(); this.open(item) }, 80)
  }

  leave(event) {
    if (event.pointerType !== "mouse") return
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.close(), 180)
  }

  focusout({ currentTarget, relatedTarget }) {
    if (relatedTarget && !currentTarget.contains(relatedTarget)) this.set(currentTarget, false)
  }

  clickOutside({ target }) {
    if (!this.element.contains(target)) this.close()
  }

  escape() {
    const open = this.itemTargets.find(item => this.isOpen(item))
    if (open) {
      this.close()
      open.querySelector("button").focus()
    } else if (!this.mobilePanelTarget.hidden) {
      this.closeMobile()
      this.mobileButtonTarget.focus()
    }
  }

  open(item) {
    this.itemTargets.forEach(other => this.set(other, other === item))
  }

  close() {
    this.itemTargets.forEach(item => this.set(item, false))
  }

  toggleMobile() {
    this.setMobile(this.mobilePanelTarget.hidden)
  }

  closeMobile() {
    this.setMobile(false)
  }

  isOpen(item) {
    return item.querySelector("button").getAttribute("aria-expanded") === "true"
  }

  set(item, open) {
    item.querySelector("button").setAttribute("aria-expanded", open)
    item.querySelector(".mega-panel").hidden = !open
  }

  setMobile(open) {
    const button = this.mobileButtonTarget
    if (open) this.close()
    this.mobilePanelTarget.hidden = !open
    button.setAttribute("aria-expanded", open)
    button.setAttribute("aria-label", open ? button.dataset.closeLabel : button.dataset.openLabel)
    document.documentElement.classList.toggle("has-open-menu", open)
    document.querySelectorAll("main, .site-footer").forEach(element => { element.inert = open })
  }
}
