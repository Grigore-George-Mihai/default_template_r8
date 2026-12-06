---
name: js-idioms
description: This skill should be used when writing, refactoring, or reviewing JavaScript / Stimulus code in this project (controllers under app/javascript/controllers/) — and by the /audit-js command. It catalogs the project's Stimulus conventions (targets / values / classes / actions / outlets, base-controller helpers) plus idiomatic modern-JS replacements for hand-rolled expressions, so JS lands on its idiomatic and house-style form. Apply when you notice a controller re-implementing something the base ApplicationController already provides, reaching for raw DOM where a Stimulus primitive fits, or verbose hand-rolled logic a built-in already expresses.
---

# JS / Stimulus idiom catalog

The single source of truth for "is this JS written the idiomatic *and* house-style
way?" Use it at **write time** (catch it as you type) and when reviewing JS drift.

This skill is the **JS sibling of `rails-idioms`** and the home of the project's
**JS-side** Stimulus conventions: the base-controller helpers, SweetAlert2 theming,
the No-HTML-in-JS rule, toasts and vendoring. The Rails-side halves of the frontend
conventions are in `app/views/CLAUDE.md`; link to them, never restate them here.

The template ships only the `base/` controllers, so most of what follows is the
standard for new code rather than a description of existing code.

**Third-party JS / CSS: everything is vendored, nothing loads from a CDN.** The CSP
(`config/initializers/content_security_policy.rb`) allows `script-src :self` only.
There's no build step; Propshaft fingerprints the files, so a bump busts the cache.
- **JS:** `bin/importmap pin <pkg>@<version>` downloads from JSPM into
  `vendor/javascript/` and writes `pin "<pkg>" # @<version>`. `bin/importmap outdated` /
  `audit` read those comments. SweetAlert2 is the only vendored package today. A package
  JSPM splits into chunks (the pin pulls several files that import each other) needs a
  single-file build instead: download `https://esm.sh/<pkg>@<version>?bundle` into
  `vendor/javascript/<pkg>.js` and add the `pin "<pkg>" # @<version>` line by hand.
- **CSS:** a package's CSS goes in `vendor/stylesheets/` with a source-URL header and is
  `@import`ed in `app/assets/tailwind/application.css` just before our overrides for it,
  never a `<link>` in `content_for :head`. A build that injects its own CSS at runtime
  (SweetAlert2's vendored `.all` build) needs no stylesheet, only our override file
  (`sweetalert.css`).

**The goal is not maximum JS cleverness.** In priority order:

1. House-style (use the base helpers + Stimulus primitives) → 2. Idiomatic
   modern JS → 3. Clear code → 4. Fewer lines → 5. **No behavior change.**

If an idiom trades #5 for #4, it's a bug, not a cleanup.

**Where the value is:** the *House-style checklist* and *Stimulus primitives*
sections pay rent — re-implementing `requestJson` or reaching for `querySelector`
where a target fits is the expensive miss. The *Modern JS idioms* table is the most
ignorable part; the *Don't auto-convert* table is where the real traps are.

## How to apply

1. **Reach for a base helper or Stimulus primitive before writing anything.** All
   controllers extend `ApplicationController` (`controllers/application_controller`).
   Before hand-rolling fetch / theming / dialogs / toasts, check the base. Before
   `querySelector` / `addEventListener` / manual `dataset` reads, check whether a
   target / action / value models it.
2. **Verify equivalence before swapping** — especially `??` vs `||` and
   `structuredClone` vs the JSON round-trip (see *Don't auto-convert*).
3. **Prefer clarity over cleverness.** These are defaults, not mandates.
4. **Respect `CLAUDE.md`.** Never fight a documented decision (SweetAlert2 only —
   never `data-turbo-confirm`; no HTML built in JS; third-party JS / CSS vendored, no CDN).

## Base controller — what it provides

All controllers extend `ApplicationController`, not `Controller` directly. It provides:

- `isDark` — `true` iff `<html data-theme>` is set to a non-`light` palette
  (`slate` / `zinc` / `neutral` / `stone`).
- `csrfToken` — the `meta[name="csrf-token"]` content (or `""`); `jsonHeaders()` uses it.
- `paramOf(element, name)` — the raw string of a target's own action param
  (`data-<identifier>-<name>-param`), for reading it outside its action, e.g. marking
  the active pill in a group. **Don't reach for `element.dataset`:** the identifier's
  `--` makes the key `base-FooLevelParam`, not the camelCase you'd guess — a
  silent `undefined`.
- `jsonHeaders()` — `Content-Type`, `Accept`, `X-CSRF-Token` headers for fetch calls.
- `requestJson(url, { method, body, signal, keepalive })` — **the** way to call our
  JSON endpoints; don't hand-roll `fetch → response.json() → if(ok)/else`. Returns
  `{ ok, status, data }`; `data` is `{}` on an empty/204 body. Don't follow a redirect
  to an HTML page with it (fetch keeps the JSON `Accept` and the page answers 406);
  have the endpoint return the target in JSON instead. `keepalive: true` is for
  fire-and-forget beacons that must survive an immediate navigation. **A network
  failure resolves as `{ ok: false, status: 0, data: {} }`** — the `!ok` branch covers
  it, so never append `.catch(() => ({ ok: false }))`. **Only an abort rejects**: a
  caller passing `signal` wraps the call in `try` and treats the `catch` as "I left"
  (return quietly), never as a failure to toast.
- `dialog({ intent, ...swalOptions })` — **the** SweetAlert2 entry point (see
  *SweetAlert2*): adds the Cancel button and `swalTheme(intent)`, returns
  `Swal.fire`'s promise.
- `invalid(message)` — for a dialog's `preConfirm`: shows `message` inside the dialog
  and keeps it open (`return this.invalid("...")`).
- `confirm({ title, text, icon, confirmText, intent, confirmColor })` — yes/no
  confirm gate over `dialog()`, returns `Promise<boolean>`. `confirmColor`
  overrides the intent color.
- `swalTheme(intent)` — the theme block `dialog()` applies; not called directly.
- `toast(message, type)` — clones a `<template data-toast-template-type="<type>">` from
  the layout into `#toasts`. Types match the flash helper: `success` / `notice` /
  `info` / `alert` / `error` / `warning`.

Not in the base yet: `cloneTemplate(template)` (clone a `<template>`'s root element for
a dialog body) and a number formatter. Add each to the base (not inline per
controller) the first time a controller needs it.

**Toast styling — single source of truth.** All toasts (Rails flash, `JobNotifier`
broadcasts, JS call sites) render through `shared/_toast.html.erb`, which mounts
`base--flash` (close button, 1.5s auto-dismiss) and takes its colours from
`tailwind_class_for(type)` (`application_helper.rb`), dark-mode aware. `#toasts` in the
layout is the visible top-right stack (`top-16`, under the sticky header). It is
`data-turbo-permanent`, so a toast still on screen survives a Turbo body swap. Its
markup is always empty server-side: every toast is appended into it — flash as an
inline `toast_stream` the layout renders after it, broadcasts and stream responses over
the wire, and `this.toast(...)` by cloning one of the per-type `<template>`s. Never
render toasts inside `#toasts` in markup — Turbo keeps the old permanent element and
drops the new page's copy, so they'd never show. **There is no JS-side colour map** —
adding a toast type is a one-line edit to `tailwind_class_for` plus the layout's
templates loop.

## SweetAlert2 — theme colours from CSS vars, never hardcoded hex

SweetAlert2 is the only dialog library — never `data-turbo-confirm`, and never a
hand-rolled overlay (`hidden fixed inset-0` partial + `modal` target toggled by
`classList`). The form-side `base--confirm` markup is in `app/views/CLAUDE.md`.
In-page UI that isn't a dialog (dropdowns, filters, a side panel) stays in the page.

- **Only `application_controller.js` imports `sweetalert2`.** A yes/no gate calls
  `this.confirm(...)`; every other dialog calls `this.dialog({ intent, ...options })`.
  The helper owns what every dialog shares, so no call site repeats it: a bare,
  non-repeat Enter in a template `<input>` submits, a `preConfirm` gets the
  confirm-button spinner, the Cancel button, SweetAlert2's default width and button
  order (never pass `width` or `reverseButtons`), and the `swalTheme(intent)` colours —
  `confirmButtonColor` from `--color-slate-700` (primary, default) or `--color-red-600`
  (danger) with hex fallbacks for the boot window, plus dark-mode `background` /
  `color` from `--bg-surface` / `--color-gray-100`. The popup border is CSS, in
  `app/assets/tailwind/sweetalert.css`. Options win over the theme; never hard-code a
  `confirmButtonColor` / `confirmColor` hex unless you need a one-off color.
- **Dialog bodies are ERB `<template>`s, never HTML strings.** The body is a
  `<template>` target in the view; its single root element uses the app's form classes
  (`text-left` wrapper, `.field-label` / `.field-input`), never `swal2-input` or inline
  styles. In JS, clone it (`cloneTemplate`, see above), set its `[data-field]` nodes
  through properties (`.value`, `.textContent`, `.hidden` — no escaping), pass
  `html: body`, and use the same node references in `didOpen` / `preConfirm`. Pass the
  cloned **element**, never `template.content` — Swal stringifies a `DocumentFragment`.
- **Titles are text.** SweetAlert2's `title` option is parsed as HTML, so `confirm()`
  passes its `title` as `titleText`. User-entered text (names, titles) is
  untrusted input: a `dialog()` caller with anything but a fixed
  string passes `titleText`, never `title`; `text` is already text-only.
- **Validate inside the dialog** — `preConfirm` returns `this.invalid("message")` (the
  dialog stays open), not a toast after it closes. When a failed save should keep what
  the user typed, make the request inside an async `preConfirm` and
  `return ok || this.invalid(...)`.
- **Modal-driven actions that update the page** (PATCH / DELETE): `fetch` with
  `Accept: text/vnd.turbo-stream.html`, then `Turbo.renderStreamMessage(await response.text())`
  **when the response is a stream**. The controller answers with `turbo_stream.replace(...)`
  on success and a toast on failure, and the global `ErrorHandler` answers other
  failures (404…) with a toast stream too — so a stream already carries its own
  feedback. Toast from JS only for a non-stream `!ok` or a network rejection; toasting
  on every `!ok` stacks a second toast on the server's.

## House-style checklist — use the base, don't re-implement

| Hand-rolled in a controller | Use the base helper | Notes |
|---|---|---|
| `fetch(url).then(r => r.json())` + `if (r.ok)` to **our** endpoints | `this.requestJson(url, { method, body, signal })` | returns `{ ok, status, data }`; `data` is `{}` on 204 |
| inline `meta[name="csrf-token"]` lookup | `this.csrfToken` | `jsonHeaders()` already sets it |
| `import Swal` + `Swal.fire({ showCancelButton, ...this.swalTheme() })` | `await this.dialog({ intent, ...options })` | the one entry point |
| `Swal.showValidationMessage(msg); return false` in `preConfirm` | `return this.invalid(msg)` | |
| hand-rolled `Swal.fire` yes/no confirm block | `await this.confirm({ title, text, icon, confirmText, intent })` | returns `Promise<boolean>` |
| `document.documentElement.dataset.theme !== "light"` | `this.isDark` | |
| `el.dataset["base-FooXParam"]` / guessing the camelCase key | `this.paramOf(el, "x")` | |
| building a toast element by hand | `this.toast(message, type)` | clones the layout `<template>` |
| `html:` template literal / HTML escaper for a dialog body | a cloned `<template>` + `[data-field]` properties | |

**Canonical JSON-call shape** — every controller handles errors the same way:

```js
const { ok, data } = await this.requestJson(url, { method: "POST", body })
if (!ok) { // HTTP error or network failure (status 0)
  this.toast(data.errors || "Something went wrong", "error")
  return
}
// success path
```

**Carve-outs (raw `fetch` is correct here):** `requestJson` is for *same-origin* calls
with a *JSON* response. A Turbo Stream response takes raw `fetch` +
`Turbo.renderStreamMessage` (CSRF via `this.csrfToken`); so would a binary body, and a call to a
third-party host (it has its own response shape and no CSRF token).

## Reach for Stimulus primitives, not raw DOM

Write-time defaults for new code:

| Reaching for… | Prefer the primitive | Declaration |
|---|---|---|
| `this.element.querySelector(...)` for an owned node | a **target** (`this.fooTarget` / `this.fooTargets`) | `static targets = ["foo"]` |
| reading/writing `el.dataset.x` for controller state | a **value** | `static values = { open: Boolean }` |
| toggling hard-coded class strings for a state | a **class**, or an ARIA attribute the markup styles | `static classes = ["active"]` |
| `el.addEventListener` on markup you own | a **`data-action`** (`click->ctrl#method`) | auto-removed on disconnect |
| `querySelectorAll` to call into another controller | an **outlet** | `static outlets = ["base--list-filter"]` |

For selection state, prefer an ARIA attribute (`aria-current`, `aria-selected`) plus
Tailwind's `aria-[current=true]:` variants over class toggling — the markup owns the
look and the attribute also carries meaning for assistive tech. Reading a per-item id
off a **target's own** `data-*` attribute (`event.currentTarget.dataset.userId`) is
fine; it's item data, not controller state.

`querySelector` is still correct for **template-clone population** (`[data-field='x']`)
and for **third-party DOM** — those aren't controller-owned targets.

## No HTML in JS

Controllers don't build HTML with template literals or `innerHTML` strings —
SweetAlert2 dialog bodies included. Instead:

- Define `<template data-[controller]-target="xTemplate">` elements in the ERB view.
- Use `data-field="x"` attributes inside templates as population hooks.
- In JS: clone, then `querySelector("[data-field='x']").textContent = value`.
- Batch clones into a `DocumentFragment`, then one append — never loop `innerHTML +=`.
- Empty-state strings (one-liners) are the only acceptable `innerHTML` exception.

| Hand-rolled | Idiomatic | Note |
|---|---|---|
| `el.innerHTML = ""; el.appendChild(frag)` | `el.replaceChildren(frag)` | pairs with the `DocumentFragment` pattern |
| `el.innerHTML = ""` to empty a node | `el.replaceChildren()` | no-arg form |

## Modern JS idioms

| Hand-rolled | Idiomatic | Note |
|---|---|---|
| `obj && obj.a && obj.a.b` | `obj?.a?.b` | optional chaining |
| `x !== undefined && x !== null ? x : y` | `x ?? y` | see *Don't auto-convert* |
| `const a = o.a === undefined ? 1 : o.a` | `const { a = 1 } = o` | destructuring default |
| `function f(opts) { opts = opts \|\| {} }` | `function f({ a, b } = {})` | param destructuring + default |
| `arr[arr.length - 1]` | `arr.at(-1)` | |
| `pairs.reduce((h, [k, v]) => (h[k]=v, h), {})` | `Object.fromEntries(pairs)` | |
| `arr.reduce((h, x) => { (h[k(x)] ??= []).push(x); return h }, {})` | `Object.groupBy(arr, k)` | ES2024 / Baseline 2024 — fine for this app's modern-browser target |
| `el.parentElement.parentElement…` | `el.closest(selector)` | |
| `` `?type=${t}&level=${l}` `` from several params | `new URLSearchParams({ type, level })` | a single `?level=${l}` is fine inline |
| reading submit fields by hand into an object | `new FormData(form)` | |
| `el.classList.add/remove` driven by a boolean | `el.classList.toggle("x", cond)` | |
| `const copy = { ...obj }; delete copy.key` | `const { key, ...rest } = obj` | |

*Already idiomatic — leave alone:* `[...new Set(arr)]`, `arr.filter(Boolean)`,
`Object.keys(obj).length === 0`, `selected ??= node` (first match wins).

## Don't auto-convert — verify semantics first

| Tempting swap | Only correct when… | The trap |
|---|---|---|
| `\|\|` → `??` | you want to keep `0` / `""` / `false` and only replace `null`/`undefined` | `0 \|\| 5` → 5 but `0 ?? 5` → 0. Counts and amounts are often a real `0` |
| `x.foo` → `x?.foo` | `x` may be nullish *and* a nullish result is acceptable | can mask a real bug |
| `JSON.parse(JSON.stringify(o))` → `structuredClone(o)` | `o` is JSON-shaped with no `Date`/function/`undefined` you relied on the round-trip to coerce | `structuredClone` keeps `undefined`, preserves `Date`, and **throws** on functions |
| `.map(...).flat()` → `.flatMap(...)` | the flatten depth is exactly 1 | |
| sync `connect()` → `async connect()` | never — Stimulus does **not** await lifecycle callbacks | code after the first `await` can run after `disconnect()` on a fast Turbo nav. Kick off async work from a sync `connect()`, guarded by an `AbortController` aborted in `disconnect()` |
| `for...of` → `.forEach` | you don't `await`, `break`, or `return` inside | |
| `.map(...)` for side effects | never — use `for...of` / `.forEach` | allocates a throwaway array |
| removing a `connect()` field re-init | the controller never reconnects on the same instance | re-init guards Turbo reconnect (`base--confirm` re-arms `#confirmed`) |

## Stimulus lifecycle hygiene

- **Prefer `data-action` to manual listeners** — no teardown to forget. Reach for
  `addEventListener` only for `window`/`document` events an action can't model.
- **Balance every manual listener** with a `removeEventListener` in `disconnect()`;
  store the bound handler in a `#private` field (an inline arrow can't be removed).
  `base--flash` clears its timer the same way.
- **Private state is `#private`**, declared in the class; re-init mutable fields in
  `connect()` for reconnect safety.
- **Lifecycle callbacks stay synchronous** — see the `async connect()` row.
- **Outlets over globals** for cross-controller calls; guard with
  `this.xOutlets[0]`, not `hasXOutlet` (which is true before the controller connects).
- **No raw `history.pushState` / `replaceState`** in a controller — it breaks Turbo's
  Back. The first page that needs in-page URL changes adds one base helper for it
  (documented here) that every controller uses.
- **Turbo Frames** (a side panel that loads into a `turbo_frame_tag`) need no JS to load;
  a controller that reacts to a frame load listens with
  `data-action="turbo:frame-load->ctrl#method"`, not a document listener.

## When to grow this skill

Add a row when you hit a hand-rolled JS expression a built-in already expresses and it
recurs, or a new base helper lands that controllers should adopt. **A new
base-controller helper is documented here, not in CLAUDE.md.** If a section outgrows a
screen, split it into `references/<topic>.md` and link it. One activation context =
one skill.
