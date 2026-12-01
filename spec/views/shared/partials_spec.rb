# frozen_string_literal: true

require "rails_helper"

RSpec.describe "shared/partials", type: :view do
  describe "page_header" do
    it "renders the title and subtitle, without an actions row when no block is given" do
      render partial: "shared/partials/page_header", locals: { title: "Reports", subtitle: "Monthly totals" }

      expect(rendered).to include("Reports", "Monthly totals")
      expect(rendered).not_to include("sm:flex-row")
    end

    it "renders the block as actions" do
      render(layout: "shared/partials/page_header", locals: { title: "Reports" }) { "<button>Export</button>".html_safe }

      expect(rendered).to include("sm:flex-row", "<button>Export</button>")
    end
  end

  describe "form_errors" do
    let(:user) { User.new.tap(&:validate) }

    it "points at the inline fields and lists only the other messages" do
      render partial: "shared/partials/form_errors", locals: { errors: user.errors, inline: %i[email password] }

      expect(rendered).to include("Please fix the highlighted fields below.", "First name can&#39;t be blank")
      expect(rendered).not_to include("Email can&#39;t be blank")
    end

    it "renders nothing without errors" do
      render partial: "shared/partials/form_errors", locals: { errors: User.new.errors }

      expect(rendered).to be_blank
    end
  end

  describe "count_footer" do
    it "shows the range and total" do
      render partial: "shared/partials/count_footer", locals: { from: 1, to: 25, count: 40, noun: "runs" }

      expect(rendered).to include("Showing 1–25 of 40 runs")
    end
  end

  describe "stat_tiles" do
    it "renders a tile per label and value" do
      render partial: "shared/partials/stat_tiles", locals: { tiles: [["Users", 1209], ["Admins", 43]], grid: "grid-cols-2" }

      expect(rendered).to include("Users", "1209", "Admins", "43")
    end
  end

  describe "progress_bar" do
    it "shows the count and fills the bar to the share done" do
      render partial: "shared/partials/progress_bar", locals: { label: "Imports", done: 3, total: 12, unit: "kinds" }

      expect(rendered).to include("Imports", "3 / 12 kinds", "width: 25%")
    end

    it "shows an empty bar when the total is zero" do
      render partial: "shared/partials/progress_bar", locals: { label: "Imports", done: 0, total: 0 }

      expect(rendered).to include("width: 0%")
    end
  end
end
