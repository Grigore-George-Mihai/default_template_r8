# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { user: 0, admin: 1 }, validate: true
  # Light, or a dark palette that remaps gray-* (app/assets/tailwind/theme.css); set on <html data-theme>.
  enum :theme, { light: "light", slate: "slate", zinc: "zinc", neutral: "neutral", stone: "stone" },
       prefix: true, validate: true

  with_options presence: true do
    validates :first_name, :last_name, :time_zone
  end
  validate :time_zone_is_recognized

  # Every request runs in this zone (ApplicationController#use_user_time_zone). UTC fallback for a stored zone that
  # bypassed validation or that tzinfo dropped.
  def local_time_zone
    ActiveSupport::TimeZone[time_zone] || Time.zone_default
  end

  private

  def time_zone_is_recognized
    return if time_zone.blank? || ActiveSupport::TimeZone[time_zone]

    errors.add(:time_zone, "is not a recognized time zone")
  end
end
