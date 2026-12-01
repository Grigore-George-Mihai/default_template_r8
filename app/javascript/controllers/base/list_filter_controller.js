import ApplicationController from "controllers/application_controller"

// Filters a list as you type — client-side, no request. An item stays when its
// `data-filter-text` contains the query; both sides are normalized here, so the view
// writes the raw text and case, accents and extra spaces don't stop a match. An item with
// several names lists them one per line — newlines survive, so a query can't span two. An
// item standing for several things (a group card) sets `data-filter-count`,
// which the count adds up instead of counting it once.
// Keep the input, the overall count and the no-match line (empty, with a query span) outside
// whatever re-renders the items: the query then survives a re-render — itemTargetConnected
// applies it to new items, and a morph is kept from un-hiding the filtered-out ones.
// A list split into optional `section` targets can give each its own `count`: a count
// inside a section counts that section's items, one outside counts them all. Section
// counts re-render with their items, so a count that connects fills itself (a morph keeps
// the items connected, so they alone wouldn't refill it). Sections are never opened, closed
// or hidden here — the counts say where the matches are.
export default class extends ApplicationController {
  static targets = ["input", "item", "count", "empty", "query", "section"]

  connect() {
    this.element.addEventListener("turbo:before-morph-attribute", this.#keepHidden)
    this.#summarize() // an empty list has no items to trigger it
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-morph-attribute", this.#keepHidden)
  }

  filter() {
    const query = this.#query
    for (const item of this.itemTargets) this.#apply(item, query)
    this.#summarize()
  }

  clear() {
    this.inputTarget.value = ""
    this.filter()
  }

  itemTargetConnected(item) {
    this.#apply(item)
    this.#summarizeSoon()
  }

  itemTargetDisconnected() {
    this.#summarizeSoon()
  }

  countTargetConnected() {
    this.#summarizeSoon()
  }

  get #query() {
    return this.#normalize(this.inputTarget.value)
  }

  // Lowercased before the accents are stripped: lowercasing can itself add a combining mark ("İ").
  #normalize(text) {
    return text.toLowerCase().normalize("NFD").replace(/\p{Diacritic}/gu, "").trim().replace(/[^\S\n]+/g, " ")
  }

  #apply(item, query = this.#query) {
    item.hidden = query !== "" && !this.#normalize(item.dataset.filterText).includes(query)
  }

  // A re-render connects and disconnects every item one by one: summarize once, after the
  // whole batch, instead of once per item.
  #summarizeSoon() {
    if (this.#summaryQueued) return

    this.#summaryQueued = true
    queueMicrotask(() => {
      this.#summaryQueued = false
      this.#summarize()
    })
  }

  // "12" items, or "3 of 12" while filtering; the no-match line only when a query hides all.
  #summarize() {
    const filtering = this.#query !== ""
    const items = this.itemTargets

    for (const counter of this.countTargets) {
      const section = this.sectionTargets.find((target) => target.contains(counter))
      const { total, visible } = this.#tally(section ? items.filter((item) => section.contains(item)) : items)
      counter.textContent = filtering ? `${visible} of ${total}` : `${total}`
    }

    const { total, visible } = this.#tally(items)
    this.emptyTarget.hidden = !(filtering && total > 0 && visible === 0)
    this.queryTarget.textContent = this.inputTarget.value.trim()
  }

  // An item standing for several things counts as its `data-filter-count`.
  #tally(items) {
    const count = (list) => list.reduce((sum, item) => sum + Number(item.dataset.filterCount ?? 1), 0)
    return { total: count(items), visible: count(items.filter((item) => !item.hidden)) }
  }

  // A morph syncs attributes with the server's markup, which never carries `hidden` —
  // without this every filtered-out item would reappear under a live query. Registered
  // here rather than as a data-action so a view can't forget it.
  #keepHidden = (event) => {
    if (event.detail.attributeName === "hidden" && this.itemTargets.includes(event.target)) event.preventDefault()
  }

  #summaryQueued = false
}
