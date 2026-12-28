import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "tab", "panel" ]

  select({ currentTarget }) {
    this.activate(currentTarget)
  }

  navigate(event) {
    const last = this.tabTargets.length - 1
    const index = this.tabTargets.indexOf(event.currentTarget)
    const after = index === last ? 0 : index + 1
    const before = index === 0 ? last : index - 1
    const next = { ArrowRight: after, ArrowDown: after, ArrowLeft: before, ArrowUp: before, Home: 0, End: last }[event.key]
    if (next === undefined) return
    event.preventDefault()
    this.activate(this.tabTargets[next])
    this.tabTargets[next].focus()
  }

  activate(selected) {
    this.tabTargets.forEach(tab => {
      tab.setAttribute("aria-selected", tab === selected)
      tab.tabIndex = tab === selected ? 0 : -1
    })
    this.panelTargets.forEach(panel => { panel.hidden = panel.id !== selected.getAttribute("aria-controls") })
    // Keeps the active tab visible when the list scrolls sideways, without moving the page.
    const list = selected.parentElement
    list.scrollTo({ left: selected.offsetLeft - (list.clientWidth - selected.offsetWidth) / 2 })
  }
}
