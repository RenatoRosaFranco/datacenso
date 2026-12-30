import { Controller } from "@hotwired/stimulus"

// Plays the API response stages when the editor enters the screen.
// Without JavaScript or with reduced motion, the first stage stays visible.
export default class extends Controller {
  static targets = [ "response" ]
  static values = { delay: { type: Number, default: 2800 } }

  connect() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.paused = false
    this.visible = false
    this.index = 0
    this.onVisibility = () => { document.hidden ? this.stop() : this.schedule() }
    this.responseTarget.addEventListener("pointerdown", this.pause)
    this.responseTarget.addEventListener("keydown", this.pause)
    this.responseTarget.addEventListener("focusin", this.pause)
    document.addEventListener("visibilitychange", this.onVisibility)
    this.observer = new IntersectionObserver(([ entry ]) => {
      this.visible = entry.isIntersecting
      this.visible ? this.schedule() : this.stop()
    }, { threshold: 0.35 })
    this.ready = requestAnimationFrame(() => this.observer.observe(this.element))
  }

  disconnect() {
    cancelAnimationFrame(this.ready)
    this.observer?.disconnect()
    this.stop()
    this.responseTarget.removeEventListener("pointerdown", this.pause)
    this.responseTarget.removeEventListener("keydown", this.pause)
    this.responseTarget.removeEventListener("focusin", this.pause)
    document.removeEventListener("visibilitychange", this.onVisibility)
  }

  pause = (event) => {
    if (event.type === "keydown" && ![ "ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Home", "End", "Enter", " " ].includes(event.key)) return
    if (event.type === "focusin" && event.target.getAttribute("role") !== "tab") return
    this.paused = true
    this.stop()
    this.responseTarget.classList.remove("is-playing")
  }

  schedule() {
    if (this.paused || !this.visible || document.hidden || !this.tabs) return
    this.stop()
    this.playStage()
    this.timer = setTimeout(() => this.advance(), this.stageDelay)
  }

  advance() {
    this.index = (this.index + 1) % this.tabs.tabTargets.length
    this.tabs.activate(this.tabs.tabTargets[this.index])
    this.schedule()
  }

  playStage() {
    const panel = this.tabs.panelTargets[this.index]
    this.responseTarget.classList.remove("is-playing")
    this.responseTarget.style.setProperty("--stage-ms", `${this.stageDelay}ms`)
    void this.responseTarget.offsetWidth
    this.responseTarget.classList.add("is-playing")
    this.reveal(panel)
  }

  reveal(panel) {
    const code = panel.querySelector("pre code")
    if (!code) return

    this.wrapLines(code).forEach((line, index) => {
      line.animate(
        [ { opacity: 0, transform: "translateY(4px)" }, { opacity: 1, transform: "none" } ],
        { duration: 180, delay: 80 + index * 45, easing: "ease-out", fill: "backwards" }
      )
    })
    panel.querySelector("p")?.animate(
      [ { opacity: 0 }, { opacity: 1 } ],
      { duration: 220, easing: "ease-out", fill: "backwards" }
    )
  }

  wrapLines(code) {
    if (code.dataset.lined === "true") return [ ...code.children ]

    const fragment = document.createDocumentFragment()
    let line = this.newLine()
    const breakLine = () => {
      fragment.append(line)
      line = this.newLine()
    }

    for (const node of [ ...code.childNodes ]) {
      if (node.nodeType === Node.TEXT_NODE) {
        node.textContent.split("\n").forEach((part, index, parts) => {
          if (part) line.append(document.createTextNode(part))
          if (index < parts.length - 1) breakLine()
        })
      } else {
        line.append(node)
      }
    }

    if (line.childNodes.length) fragment.append(line)
    code.replaceChildren(fragment)
    code.dataset.lined = "true"
    return [ ...code.children ]
  }

  newLine() {
    const line = document.createElement("span")
    line.className = "code-line"
    return line
  }

  stop() {
    clearTimeout(this.timer)
    this.timer = null
  }

  get tabs() {
    return this.application.getControllerForElementAndIdentifier(this.responseTarget, "tabs")
  }

  get stageDelay() {
    return this.index === this.tabs.tabTargets.length - 1 ? this.delayValue + 800 : this.delayValue
  }
}
