# frozen_string_literal: true

class AddThemeAndTimeZoneToUsers < ActiveRecord::Migration[8.1]
  def change
    change_table :users, bulk: true do |t|
      t.string :theme, null: false, default: "light"
      t.string :time_zone, null: false, default: "UTC"
    end
  end
end
