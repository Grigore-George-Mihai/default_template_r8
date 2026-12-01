# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  let(:user) { create(:user) }

  describe "validations" do
    %i[first_name last_name email time_zone].each do |attribute|
      it { is_expected.to validate_presence_of(attribute) }
    end

    it "rejects an unknown time zone" do
      user = build(:user, time_zone: "Mars/Olympus")

      expect(user).not_to be_valid
      expect(user.errors[:time_zone]).to include("is not a recognized time zone")
    end
  end

  describe "#local_time_zone" do
    it "returns the user's zone" do
      expect(build(:user, time_zone: "Bucharest").local_time_zone).to eq(ActiveSupport::TimeZone["Bucharest"])
    end

    it "falls back to the default zone for a stored zone tzinfo doesn't know" do
      expect(build(:user, time_zone: "Mars/Olympus").local_time_zone).to eq(Time.zone_default)
    end
  end

  describe "Devise modules" do
    let(:devise_modules) do
      %i[
        database_authenticatable
        registerable
        recoverable
        rememberable
        validatable
      ]
    end

    it "includes the required Devise modules" do
      expect(user.devise_modules).to include(*devise_modules)
    end
  end

  describe "Enums" do
    it "defines roles with correct values" do
      expect(described_class.roles).to eq("user" => 0, "admin" => 1)
    end

    it "defines the light theme and the dark palettes, light by default" do
      expect(described_class.themes.keys).to eq(%w[light slate zinc neutral stone])
      expect(described_class.new.theme).to eq("light")
    end

    it "rejects an unknown theme" do
      expect(build(:user, theme: "dark")).not_to be_valid
    end
  end
end
