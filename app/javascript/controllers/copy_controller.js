import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "source", "label" ]
  static values = { done: String, failed: String }

  connect() {
    this.idleText = this.labelTarget.textContent
  }

  disconnect() {
    clearTimeout(this.timer)
    this.labelTarget.textContent = this.idleText
  }

  async copy() {
    const source = this.sourceTargets.find(element => !element.closest("[hidden]"))
    try {
      await navigator.clipboard.writeText(source.textContent.trim())
      this.labelTarget.textContent = this.doneValue
    } catch {
      this.labelTarget.textContent = this.failedValue
    }
    clearTimeout(this.timer)
    this.timer = setTimeout(() => { this.labelTarget.textContent = this.idleText }, 2000)
  }
}
