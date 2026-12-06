# frozen_string_literal: true

module ApplicationHelper
  def tailwind_class_for(flash_type)
    {
      success: "bg-green-100 border-green-400 text-green-800 dark:bg-green-900 dark:border-green-700 dark:text-green-300",
      notice: "bg-blue-100 border-blue-400 text-blue-800 dark:bg-blue-900 dark:border-blue-700 dark:text-blue-300",
      alert: "bg-red-100 border-red-400 text-red-800 dark:bg-red-900 dark:border-red-700 dark:text-red-300",
      error: "bg-red-100 border-red-400 text-red-800 dark:bg-red-900 dark:border-red-700 dark:text-red-300",
      warning: "bg-yellow-100 border-yellow-400 text-yellow-800 dark:bg-yellow-900 dark:border-yellow-700 dark:text-yellow-300",
      info: "bg-blue-100 border-blue-400 text-blue-800 dark:bg-blue-900 dark:border-blue-700 dark:text-blue-300"
    }.fetch(flash_type.to_sym,
            "bg-gray-100 border-gray-400 text-gray-800 dark:bg-gray-700 dark:border-gray-600 dark:text-gray-300")
  end

  def nav_link_class(*controllers, variant: :default)
    active = controllers.map(&:to_s).include?(controller_name)
    case variant
    when :menu
      base = "block rounded-lg px-3 py-2 text-sm font-medium transition"
      if active
        "#{base} bg-gray-100 dark:bg-white/15 text-gray-900 dark:text-white"
      else
        "#{base} text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-white/10 hover:text-gray-900 dark:hover:text-white"
      end
    else
      base = "rounded-lg px-3 py-1.5 text-sm font-medium transition"
      if active
        "#{base} bg-gray-100 dark:bg-white/15 text-gray-900 dark:text-white"
      else
        "#{base} text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-white/10 hover:text-gray-900 dark:hover:text-white"
      end
    end
  end

  # Extra options (e.g. `data:`) pass through to link_to.
  def nav_link(label, path, controller:, variant: :default, **)
    link_to label, path, class: nav_link_class(*Array(controller), variant: variant), **
  end

  # Rounded pill (a status, a type…); the caller passes the colour classes.
  def badge(label, color:, size: :sm)
    css = size == :lg ? "px-3 py-1 text-sm font-semibold" : "px-2 py-0.5 text-xs font-medium"
    tag.span label, class: "inline-flex items-center rounded-full #{css} #{color}"
  end

  # Header dropdowns as label => [[link label, path, controller_name], …], e.g.
  # { "Reports" => [["Sales", sales_reports_path, :sales]] }. The desktop and mobile menus both render from
  # this, and a dropdown is highlighted when the current page is one of its links.
  def nav_menus
    {}
  end

  # Mounted admin tools for the header's Admin menus (desktop + mobile), as label => path. They open in a new tab.
  def admin_tool_links
    links = { "Sidekiq" => "/sidekiq", "PgHero" => "/pghero" }
    Rails.env.development? ? links.merge("Mailbox" => "/letter_opener") : links
  end
end
