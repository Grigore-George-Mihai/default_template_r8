# frozen_string_literal: true

require "rails_helper"

RSpec.describe ErrorHandler, type: :controller do
  render_views

  controller(ApplicationController) do
    def show
      User.find(params[:id])
    end
  end

  before do
    routes.draw { get "anonymous/:id" => "anonymous#show" }
    sign_in create(:user)
  end

  describe "RecordNotFound" do
    it "redirects HTML requests with the model's name, not the SQL" do
      get :show, params: { id: 0 }

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq "User not found"
    end

    it "answers Turbo Stream requests with an error toast and no flash" do
      get :show, params: { id: 0 }, format: :turbo_stream

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include('action="append" target="toasts"', "User not found")
      expect(response.body).not_to include("WHERE")
      expect(flash[:alert]).to be_nil
    end

    it "answers JSON requests with the message" do
      get :show, params: { id: 0 }, format: :json

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to eq("errors" => "User not found")
    end
  end
end
