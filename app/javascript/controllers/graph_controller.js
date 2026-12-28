import { Controller } from "@hotwired/stimulus"

// Selects nodes, highlights their direct links, reveals dependent nodes and
// can isolate the path from beneficial owners to the verified company.
export default class extends Controller {
  static targets = [ "node", "link", "detail", "reset", "ubo", "expand" ]

  connect() {
    this.initial = this.nodeTargets.find(node => node.getAttribute("aria-pressed") === "true").dataset.id
    this.reset()
  }

  reset() {
    this.expanded = new Set()
    this.owners = false
    this.show(this.initial)
  }

  select({ currentTarget }) {
    const { id } = currentTarget.dataset
    if (this.nodeTargets.some(node => node.dataset.parent === id)) this.expanded.add(id)
    this.owners = false
    this.show(id)
  }

  toggleOwners() {
    this.owners = !this.owners
    this.show(this.current)
  }

  expandAll() {
    this.nodeTargets.forEach(node => { if (node.dataset.parent) this.expanded.add(node.dataset.parent) })
    this.show(this.current)
  }

  show(id) {
    this.current = id
    const hidden = new Set()
    const near = new Set([ id ])

    for (const node of this.nodeTargets) {
      const { parent } = node.dataset
      node.hidden = Boolean(parent) && !this.expanded.has(parent)
      if (node.hidden) hidden.add(node.dataset.id)
      node.setAttribute("aria-pressed", node.dataset.id === id)
      const more = node.querySelector("[data-graph-more]")
      if (more) more.hidden = this.expanded.has(node.dataset.id)
    }
    for (const link of this.linkTargets) {
      const { from, to } = link.dataset
      const active = this.owners ? "control" in link.dataset : from === id || to === id
      link.toggleAttribute("data-off", hidden.has(from) || hidden.has(to))
      link.toggleAttribute("data-active", active)
      if (active) near.add(from).add(to)
    }
    this.nodeTargets.forEach(node => node.toggleAttribute("data-far", !near.has(node.dataset.id)))
    this.detailTargets.forEach(detail => { detail.hidden = detail.dataset.id !== id })
    this.element.toggleAttribute("data-owners", this.owners)
    this.uboTargets.forEach(button => button.setAttribute("aria-pressed", this.owners))
    this.expandTargets.forEach(button => { button.hidden = this.nodeTargets.every(node => !node.hidden) })
    this.resetTargets.forEach(button => { button.hidden = id === this.initial && this.expanded.size === 0 && !this.owners })
  }
}
