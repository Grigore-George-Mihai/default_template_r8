# Views

JS-side conventions (base controller, SweetAlert2, toasts) are in the `js-idioms`
skill; theming, the slate accent and `dark:` pairs are in the root `CLAUDE.md`.

## Partials, icons, nav
- **Partials:** in a `partials/` subdir, always rendered by full path:
  `render "shared/partials/page_header", title: …` (a new feature's go in
  `<feature>/partials/`). The one flat app partial is `shared/_toast` (Devise's generated
  `devise/shared/_links` stays where Devise puts it), rendered from `JobNotifier`, `toast_stream` and the layout's toast
  templates by that path. Everything else under `shared/` lives in `shared/partials/`
  (`page_header`, `breadcrumb`, `pagy_nav`, `count_footer`, `form_errors`, `stat_tiles`,
  `progress_bar`); the layout's own pieces are in `layouts/partials/`.
- **Page structure:** pages start with `shared/partials/page_header` (title, subtitle,
  actions as a block). Headline numbers use `stat_tiles`, progress `progress_bar`,
  pills `badge(label, color:)`. A show page's trail above the header is `shared/partials/breadcrumb` (`crumbs: [[label, path], …]`, a nil path is plain text).
- **Icons:** `icon "name"` (rails_icons, Lucide; files in `app/assets/svg/icons/lucide/`).
  Add an icon by copying its SVG there, not by inlining it in a view.
- **Nav helpers:** `nav_link` builds the `<a>` with active state; `nav_link_class`
  returns just the class string, for `<summary>` dropdown triggers that can't be `<a>`
  tags (it accepts several controllers). Both key off `controller_name` (`:registrations`,
  not `"devise/registrations"`). Never use `controller_name` / `controller_path` inline in views for nav state. Dropdowns are
  `<details name="nav-menu">` closed by `base--nav-dropdown`; the data dropdowns come
  from `nav_menus` (label => `[[link, path, controller_name], …]`), rendered for desktop and mobile, so a new
  page's link is one entry there; admin links come from `admin_tool_links`.
- **Confirms** use `base--confirm` on the form (SweetAlert2; never
  `data-turbo-confirm` — the rest of the dialog rules are in `js-idioms`):
  `form: { data: { controller: "base--confirm", action: "submit->base--confirm#submit", "base--confirm-title-value": "...", "base--confirm-text-value": "...", "base--confirm-confirm-text-value": "Delete", "base--confirm-icon-value": "warning" } }`.
  Destructive actions add `"base--confirm-intent-value": "danger"`.
- **User-entered text is untrusted.** Let ERB escape it, never `raw` / `html_safe`.
- **Turbo:** a page that a job updates subscribes with `turbo_stream_from current_user, :<scope>`
  and declares `turbo_refreshes_with method: :morph, scroll: :preserve`; the job calls
  `JobNotifier.refresh(user, scope: :<scope>)`. A panel that loads on click is a `turbo_frame_tag`
  the link targets (`data: { turbo_frame: "details_panel" }`).

## Tables + pagination
- **Header cells** use `.th` (`app/assets/tailwind/tables.css`) plus their padding and
  alignment.
- **Paginate growing collections:** a table with one row per record created over time
  (orders, runs) is paginated with `pagy(...)` in the controller and
  `render "shared/partials/pagy_nav", pagy: @pagy, noun: "..."` under the `</table>`,
  inside the non-empty branch (each table owns its empty state). Branch on the page's
  records (`@records.empty?`), not a total count — pagy returns an empty page for an
  out-of-range `?page=`. Tables with a small fixed size (a record's line items, a
  settings list) aren't paginated.
- **One page size:** 20, set once as `Pagy::OPTIONS[:limit]` in
  `config/initializers/pagy.rb` — no per-controller `limit:`.
- **Footer:** `shared/partials/count_footer` (`from:, to:, count:, noun:`, optional
  `nav:` HTML) is the one "Showing X–Y of N <noun>" line. Pass trailing content as
  `nav:`, not a block — a partial always receives a block in Rails, so a block-less
  `yield` would fall back to the layout's content. `pagy_nav` always renders it, passing
  the page links as `nav:` only when there's more than one page.

## Buttons
All page-level actions use the named classes in `app/assets/tailwind/buttons.css` and
`icons.css`. Never copy raw class chains; add per-use modifiers (`w-full`, `mt-*`)
alongside the named class. `.btn-outlined*` rest on `bg-(--bg-input)` so they sit
lighter than `.btn-muted` on dark palettes; pick by intent, not visual weight.

| Class | Where to use |
|---|---|
| `.btn-primary` | Primary action — Save, Submit, Sign In |
| `.btn-primary-sm` | Compact primary — page-header "New Report" |
| `.btn-outlined` | Page-header Edit / Show — neutral resting, slate-tinted hover |
| `.btn-outlined-danger` | Page-header Delete / "Delete Account" — red text, red-tinted hover |
| `.btn-muted` | Cancel, Back — full form size |
| `.btn-muted-sm` | Compact muted page-header action |
| `.btn-icon` | Row-action icon button — `p-1.5`, gray hover |
| `.btn-icon-danger` | Row-action delete icon button — `p-1.5`, red hover |

**Labels are Title Case** — every button, button-styled link and confirm-dialog
button: "New Report", "Save Changes", "Yes, Delete". Short words (a, an, the, as, of, in,
with, to, and, or) stay lowercase unless first. Headings, menu items, checkbox labels
and plain-text links keep sentence case.

The compact header tier (`.btn-primary-sm`, `.btn-outlined`, `.btn-outlined-danger`,
`.btn-muted-sm`) shares `px-3 py-1.5 text-sm` + a border, so a row of mixed header
buttons has one height. Don't put the full-size `.btn-muted` next to them.

## Forms
Every form (resource forms, Profile, Devise pages, filter bars) follows one standard.

- **Field classes:** the `.field-*` classes in `app/assets/tailwind/inputs.css`
  (`field-label`, `field-input`, `field-checkbox`, `field-checkbox-label`, `field-hint`,
  `field-error`). Never copy raw input class chains; size tweaks go alongside
  (`field-input w-28`). Every label is tied to its input (`f.label`, or `for=`/`id`);
  an input with no visible label gets an `aria-label`.
- **Errors:** `config/initializers/form_builder.rb` owns them. A builder field with
  class `field-input` gains `field-input-invalid` when `f.object` has errors on it, and
  `<%= f.field_error :attr %>` renders the message under it. The
  `shared/partials/form_errors` banner is the form's first child and takes `inline:` —
  the attributes the form renders `f.field_error` for; it shows one "Please fix the
  highlighted fields below." line and lists only errors with no field of their own
  (`:base`, hidden fields). Rails' `field_with_errors` wrapper is disabled. Devise's
  sign-in has no field errors (a failed login is a flash), so it renders neither.
- **Validation:** the server owns it — `form_with(model: …)` defaults to `novalidate`
  (same initializer), so browser popups never pre-empt the inline errors; keep
  `required` / `min` / `step` in the markup for accessibility.
- **Form page layout:** new/edit pages wrap in `mx-auto w-full max-w-screen-md`, render
  `page_header` (no back arrow — Cancel is the way back), then a
  `bg-(--bg-surface) rounded-xl border border-(--ui-border) shadow-sm p-6` card. Forms
  use `space-y-6` between rows and end with a `flex gap-3 pt-2` row of `.btn-primary` +
  `.btn-muted` Cancel.
- **Page widths — three fixed tiers, never viewport fractions** (`w-1/2`, `md:w-3/4`):
  **wide** `w-full max-w-screen-xl mx-auto` — lists, dashboards, the home page,
  Profile; **narrow** `mx-auto w-full max-w-screen-md` — new/edit forms,
  show pages; **auth** `max-w-md` centred — Devise cards. The layout's `<main>` is the
  shared `max-w-screen-2xl` box; pages pick a tier inside it.
- **Submit text:** `"Add <Thing>"` on create, `"Save Changes"` on edit. Action forms
  keep a verb for what they do — "Sign In", "Send Reset Instructions", "Export".
