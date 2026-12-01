# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#tailwind_class_for" do
    {
      success: "bg-green-100",
      notice: "bg-blue-100",
      alert: "bg-red-100",
      error: "bg-red-100",
      warning: "bg-yellow-100",
      info: "bg-blue-100",
      unknown: "bg-gray-100"
    }.each do |flash_type, expected_prefix|
      it "returns a class string starting with '#{expected_prefix}' for :#{flash_type}" do
        expect(helper.tailwind_class_for(flash_type)).to include(expected_prefix)
      end
    end
  end

  describe "#badge" do
    it "renders a small pill with the given colour" do
      classes = "inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium bg-amber-100 text-amber-800"

      expect(helper.badge("Gold", color: "bg-amber-100 text-amber-800")).to eq %(<span class="#{classes}">Gold</span>)
    end

    it "renders a larger pill with size: :lg" do
      expect(helper.badge("Gold", color: "bg-amber-100", size: :lg)).to include("px-3 py-1 text-sm font-semibold")
    end
  end

  describe "#nav_link" do
    before { allow(helper).to receive(:controller_path).and_return("home") }

    it "highlights the link when the current controller is one of its controllers" do
      link = helper.nav_link("Home", "/", controller: %w[home dashboards])

      expect(link).to include('href="/"', ApplicationHelper::NAV_LINK_ACTIVE)
    end

    it "leaves other links plain, as dropdown rows with variant: :menu" do
      link = helper.nav_link("Profile", "/users/edit", controller: "devise/registrations", variant: :menu)

      expect(link).to include("block px-3 py-2", "hover:bg-gray-100")
      expect(link).not_to include(ApplicationHelper::NAV_LINK_ACTIVE)
    end
  end

  describe "#admin_tool_links" do
    it "lists the mounted admin tools" do
      expect(helper.admin_tool_links).to include("Sidekiq" => "/sidekiq", "PgHero" => "/pghero")
    end
  end

  describe "#nav_menus" do
    it "starts empty, for the app to fill" do
      expect(helper.nav_menus).to eq({})
    end
  end
end
