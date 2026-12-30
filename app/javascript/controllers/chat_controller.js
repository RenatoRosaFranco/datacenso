import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "panel", "launcher", "log", "input", "submit", "openIcon", "closeIcon", "avatar", "faqsTrack" ]
  static values = {
    url: String,
    you: String,
    assistant: String,
    sending: String,
    typing: String,
    failed: String,
    openLabel: String,
    closeLabel: String
  }

  connect() {
    this.history = []
    this.busy = false
    this.faqsDrag = null
    this.suppressAsk = false
    this.typingRow = null
    this.onKey = (event) => { if (event.key === "Escape" && this.isOpen) this.close() }
    document.addEventListener("keydown", this.onKey)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKey)
  }

  get isOpen() {
    return !this.panelTarget.hidden
  }

  toggle() {
    if (this.isOpen) this.close()
    else this.reveal()
  }

  reveal() {
    this.panelTarget.hidden = false
    this.launcherTarget.setAttribute("aria-expanded", "true")
    this.launcherTarget.setAttribute("aria-label", this.closeLabelValue)
    this.openIconTarget.hidden = true
    this.closeIconTarget.hidden = false
    this.inputTarget.focus()
  }

  ask({ params: { question } }) {
    if (this.suppressAsk) {
      this.suppressAsk = false
      return
    }
    if (this.busy || !question) return
    this.inputTarget.value = question
    this.element.querySelector(".chat-form").requestSubmit()
  }

  startFaqsDrag(event) {
    if (event.pointerType === "touch" || event.button !== 0) return

    this.faqsDrag = {
      pointerId: event.pointerId,
      startX: event.clientX,
      startScroll: this.faqsTrackTarget.scrollLeft,
      moved: false
    }
  }

  dragFaqs(event) {
    if (!this.faqsDrag || event.pointerId !== this.faqsDrag.pointerId) return

    const delta = event.clientX - this.faqsDrag.startX
    if (!this.faqsDrag.moved && Math.abs(delta) < 10) return

    if (!this.faqsDrag.moved) {
      this.faqsDrag.moved = true
      this.faqsTrackTarget.setPointerCapture(event.pointerId)
      this.faqsTrackTarget.classList.add("is-dragging")
    }
    this.faqsTrackTarget.scrollLeft = this.faqsDrag.startScroll - delta
  }

  endFaqsDrag(event) {
    if (!this.faqsDrag || event.pointerId !== this.faqsDrag.pointerId) return

    this.suppressAsk = this.faqsDrag.moved
    this.faqsTrackTarget.classList.remove("is-dragging")
    if (this.faqsTrackTarget.hasPointerCapture(event.pointerId)) {
      this.faqsTrackTarget.releasePointerCapture(event.pointerId)
    }
    this.faqsDrag = null
    if (this.suppressAsk) requestAnimationFrame(() => { this.suppressAsk = false })
  }

  close() {
    this.panelTarget.hidden = true
    this.launcherTarget.setAttribute("aria-expanded", "false")
    this.launcherTarget.setAttribute("aria-label", this.openLabelValue)
    this.openIconTarget.hidden = false
    this.closeIconTarget.hidden = true
    this.launcherTarget.focus()
  }

  submitOnEnter(event) {
    if (event.key !== "Enter" || event.shiftKey) return
    event.preventDefault()
    this.element.querySelector(".chat-form").requestSubmit()
  }

  async send(event) {
    event.preventDefault()
    if (this.busy) return

    const content = this.inputTarget.value.trim()
    if (!content) return

    this.append("user", content)
    this.history.push({ role: "user", content })
    this.inputTarget.value = ""
    this.setBusy(true)
    this.showTyping()

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content
        },
        body: JSON.stringify({ messages: this.history })
      })
      const data = await response.json().catch(() => ({}))
      if (!response.ok || !data.reply) throw new Error(data.error || this.failedValue)

      this.hideTyping()
      this.append("assistant", data.reply)
      this.history.push({ role: "assistant", content: data.reply })
    } catch (error) {
      this.hideTyping()
      this.history.pop()
      this.append("error", error.message || this.failedValue)
    } finally {
      this.setBusy(false)
      this.inputTarget.focus()
    }
  }

  append(kind, text) {
    const item = document.createElement("article")
    item.className = `chat-message chat-message-${kind}`

    if (kind !== "error") {
      const label = document.createElement("p")
      label.className = "chat-message-label"
      label.textContent = kind === "user" ? this.youValue : this.assistantValue
      item.append(label)
    }

    const body = document.createElement("div")
    body.className = "chat-message-body"
    if (kind === "assistant") this.renderMarkdown(body, text)
    else body.textContent = text
    item.append(body)

    if (kind === "assistant") {
      const row = document.createElement("div")
      row.className = "chat-row chat-row-assistant"
      row.append(this.avatarTarget.content.firstElementChild.cloneNode(true), item)
      this.logTarget.append(row)
    } else {
      this.logTarget.append(item)
    }

    this.scrollLog()
  }

  renderMarkdown(container, text) {
    const lines = text.replace(/\r\n/g, "\n").trim().split("\n")
    let index = 0

    while (index < lines.length) {
      if (!lines[index].trim()) {
        index += 1
        continue
      }

      if (/^\s*[-*]\s+/.test(lines[index])) {
        const list = document.createElement("ul")
        while (index < lines.length && /^\s*[-*]\s+/.test(lines[index])) {
          const item = document.createElement("li")
          this.appendInline(item, lines[index].replace(/^\s*[-*]\s+/, ""))
          list.append(item)
          index += 1
        }
        container.append(list)
        continue
      }

      const paragraph = document.createElement("p")
      let first = true
      while (index < lines.length && lines[index].trim() && !/^\s*[-*]\s+/.test(lines[index])) {
        if (!first) paragraph.append(document.createElement("br"))
        this.appendInline(paragraph, lines[index])
        first = false
        index += 1
      }
      container.append(paragraph)
    }
  }

  appendInline(parent, text) {
    const pattern = /\*\*(.+?)\*\*|(\/(?:demonstracao|en\/demo|es\/demostracion))/g
    let lastIndex = 0
    let match

    while ((match = pattern.exec(text))) {
      if (match.index > lastIndex) parent.append(document.createTextNode(text.slice(lastIndex, match.index)))

      if (match[1]) {
        const strong = document.createElement("strong")
        this.appendInline(strong, match[1])
        parent.append(strong)
      } else {
        const link = document.createElement("a")
        link.href = match[2]
        link.textContent = match[2]
        parent.append(link)
      }

      lastIndex = match.index + match[0].length
    }

    if (lastIndex < text.length) parent.append(document.createTextNode(text.slice(lastIndex)))
  }

  showTyping() {
    this.hideTyping()

    const item = document.createElement("article")
    item.className = "chat-message chat-message-assistant chat-message-typing"
    item.setAttribute("aria-label", this.typingValue)

    const label = document.createElement("p")
    label.className = "chat-message-label"
    label.textContent = this.assistantValue
    item.append(label)

    const dots = document.createElement("p")
    dots.className = "chat-typing-dots"
    dots.setAttribute("aria-hidden", "true")
    dots.append(document.createElement("span"), document.createElement("span"), document.createElement("span"))
    item.append(dots)

    const row = document.createElement("div")
    row.className = "chat-row chat-row-assistant"
    row.append(this.avatarTarget.content.firstElementChild.cloneNode(true), item)
    this.typingRow = row
    this.logTarget.append(row)
    this.scrollLog()
  }

  hideTyping() {
    this.typingRow?.remove()
    this.typingRow = null
  }

  scrollLog() {
    this.logTarget.scrollTop = this.logTarget.scrollHeight
  }

  setBusy(busy) {
    this.busy = busy
    this.submitTarget.disabled = busy
    this.inputTarget.readOnly = busy
    this.submitTarget.dataset.idleLabel ||= this.submitTarget.getAttribute("aria-label")
    this.submitTarget.setAttribute("aria-label", busy ? this.sendingValue : this.submitTarget.dataset.idleLabel)
  }
}
