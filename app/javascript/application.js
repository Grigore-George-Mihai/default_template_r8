// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Turbo swaps <body> and merges <head> but only copies lang/dir onto <html>, so the server-rendered data-theme would go
// stale across a Turbo visit (signing in from the light sign-in page would keep the user's palette off until a reload).
document.addEventListener("turbo:before-render", ({ detail: { newBody } }) => {
  const theme = newBody.ownerDocument.documentElement.dataset.theme
  if (theme) document.documentElement.dataset.theme = theme
})
