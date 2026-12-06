import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

// Shared helpers for every controller.
export default class ApplicationController extends Controller {
  // True under any dark palette (data-theme on <html>, theme.css).
  get isDark() {
    const theme = document.documentElement.dataset.theme
    return !!theme && theme !== "light"
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }

  // The raw value of an action param on `element`, for reading a target's own param outside its action:
  // paramOf(button, "level") reads data-<identifier>-level-param. Read by attribute name because the identifier's "--"
  // makes the dataset key `base-FooLevelParam`, not the camelCase you'd guess.
  paramOf(element, name) {
    return element.getAttribute(`data-${this.identifier}-${name}-param`)
  }

  jsonHeaders() {
    return {
      "Content-Type": "application/json",
      "Accept":       "application/json",
      "X-CSRF-Token": this.csrfToken,
    }
  }

  // SweetAlert2 colours from the CSS variables, so dialogs match the buttons and the active palette.
  // Pass intent "danger" for destructive actions, "primary" (default) otherwise.
  swalTheme(intent = "primary") {
    const css       = getComputedStyle(document.documentElement)
    const tokens    = { primary: "--color-slate-700", danger: "--color-red-600" }
    const fallbacks = { primary: "#334155",           danger: "#dc2626" }
    const resolve   = (token, fallback) => css.getPropertyValue(token).trim() || fallback

    return {
      confirmButtonColor: resolve(tokens[intent] ?? tokens.primary, fallbacks[intent] ?? fallbacks.primary),
      ...(this.isDark ? {
        background: resolve("--bg-surface", "#1e293b"),
        color:      resolve("--color-gray-100", "#f1f5f9"),
      } : {}),
    }
  }

  // JSON request helper: JSON headers + CSRF, encodes `body` when present, and returns { ok, status, data }, where
  // data is the parsed body or {} when it's empty (e.g. 204). `keepalive: true` lets a fire-and-forget request outlive
  // a navigation. A network failure resolves like an HTTP error ({ ok: false, status: 0, data: {} }), so the caller's
  // `!ok` branch covers it. Only an abort rejects, so a caller that passed `signal` never sees a result after aborting.
  async requestJson(url, { method = "GET", body, signal, keepalive } = {}) {
    let response
    try {
      response = await fetch(url, {
        method,
        headers: this.jsonHeaders(),
        ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
        ...(signal ? { signal } : {}),
        ...(keepalive ? { keepalive } : {}),
      })
    } catch (error) {
      if (signal?.aborted) throw error
      return { ok: false, status: 0, data: {} }
    }
    const data = await response.json().catch((error) => {
      if (signal?.aborted) throw error
      return {}
    })
    return { ok: response.ok, status: response.status, data }
  }

  // The one SweetAlert2 entry point: adds the Cancel button and swalTheme(intent); `options` win over the theme
  // (confirm()'s confirmColor relies on that).
  // A preConfirm gets the confirm-button spinner while its promise is pending.
  dialog({ intent = "primary", didOpen, ...options } = {}) {
    return Swal.fire({
      showCancelButton: true,
      showLoaderOnConfirm: Boolean(options.preConfirm),
      ...this.swalTheme(intent),
      ...options,
      didOpen: (popup) => {
        // Swal submits on Enter only from its own `input:` option, not from fields in an `html:` body. Bare,
        // non-repeat Enter only, so a held key can't run preConfirm twice. The popup is rebuilt per fire, so the
        // listener never stacks.
        popup.addEventListener("keydown", (event) => {
          if (event.key !== "Enter" || event.repeat || event.isComposing) return
          if (event.shiftKey || event.ctrlKey || event.metaKey || event.altKey) return
          if (!event.target.matches("input")) return
          event.preventDefault()
          Swal.clickConfirm()
        })
        didOpen?.(popup)
      },
    })
  }

  // Shows `message` inside the open dialog and keeps it open: from preConfirm, `return this.invalid("...")`. Set as
  // text, since Swal would parse it as HTML.
  invalid(message) {
    Swal.showValidationMessage("")
    Swal.getValidationMessage().textContent = message
    return false
  }

  // Confirm dialog; resolves to true iff the user confirmed. Pass intent "danger" for destructive actions, or an
  // explicit confirmColor hex to override the intent colour. The title goes in as text (titleText), not HTML.
  async confirm({ title, text, icon = "question", confirmText = "Confirm", intent = "primary", confirmColor } = {}) {
    const { isConfirmed } = await this.dialog({
      titleText: title,
      text,
      icon,
      intent,
      confirmButtonText: confirmText,
      ...(confirmColor ? { confirmButtonColor: confirmColor } : {}),
    })
    return isConfirmed
  }

  // Appends a toast to #toasts, from the <template data-toast-template-type> the layout renders per type.
  toast(message, type = "info") {
    const template = document.querySelector(`template[data-toast-template-type="${type}"]`)
                  ?? document.querySelector(`template[data-toast-template-type="info"]`)
    if (!template) return

    const node = template.content.firstElementChild.cloneNode(true)
    node.querySelector("[data-toast-message]").textContent = message
    document.getElementById("toasts")?.appendChild(node)
  }
}
