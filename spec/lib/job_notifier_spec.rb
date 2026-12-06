# frozen_string_literal: true

require "rails_helper"

RSpec.describe JobNotifier do
  let(:user) { create(:user) }

  before do
    allow(Turbo::StreamsChannel).to receive(:broadcast_append_to)
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    allow(Turbo::StreamsChannel).to receive(:broadcast_refresh_to)
  end

  describe ".toast" do
    it "broadcasts an append to [user, :jobs] targeting #toasts" do
      described_class.toast(user, message: "Report ready", type: :success)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_append_to).with(
        [user, :jobs],
        target: "toasts", partial: "shared/toast",
        locals: { message: "Report ready", type: :success }
      )
    end
  end

  describe ".silence" do
    it "mutes toasts inside the block" do
      described_class.silence { described_class.toast(user, message: "Report ready", type: :success) }

      expect(Turbo::StreamsChannel).not_to have_received(:broadcast_append_to)
    end

    it "still sends frame replaces, so an open tab stays current" do
      described_class.silence do
        described_class.replace(user, target: "report", partial: "p", locals: {})
      end

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to)
    end

    it "unmutes after the block, even when it raises" do
      expect { described_class.silence { raise "boom" } }.to raise_error("boom")
      described_class.toast(user, message: "Report ready", type: :success)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_append_to)
    end
  end

  describe ".event" do
    it "broadcasts an append to [user, :jobs] targeting #job_events" do
      described_class.event(user, name: "report-exported")

      expect(Turbo::StreamsChannel).to have_received(:broadcast_append_to).with(
        [user, :jobs],
        target: "job_events", partial: "shared/job_event",
        locals: { name: "report-exported" }
      )
    end
  end

  describe ".replace" do
    it "broadcasts a replace to [user, :jobs] with the given locals" do
      described_class.replace(user, target: "row", partial: "reports/partials/report", locals: { report: user })

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to)
        .with([user, :jobs], target: "row", partial: "reports/partials/report", locals: { report: user },
                             attributes: { method: nil })
    end

    it "passes method: :morph on as the stream's method attribute" do
      described_class.replace(user, target: "row", partial: "p", locals: {}, method: :morph)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to)
        .with([user, :jobs], target: "row", partial: "p", locals: {}, attributes: { method: :morph })
    end

    it "renders on the user's clock" do
      user.update!(time_zone: "Tokyo")
      zone = nil
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to) { zone = Time.zone.name }

      described_class.replace(user, target: "row", partial: "p", locals: {})

      expect(zone).to eq("Tokyo")
    end

    it "falls back to the default zone instead of raising when the user's zone is unrecognised" do
      user.update_column(:time_zone, "Not/A/Zone") # rubocop:disable Rails/SkipsModelValidations -- bypass intentional: testing bad-data fallback
      zone = nil
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to) { zone = Time.zone.name }

      described_class.replace(user, target: "row", partial: "p", locals: {})

      expect(zone).to eq("UTC")
    end
  end

  describe ".refresh" do
    it "broadcasts refresh to [user, scope]" do
      described_class.refresh(user, scope: :reports)

      expect(Turbo::StreamsChannel).to have_received(:broadcast_refresh_to).with([user, :reports])
    end
  end
end
