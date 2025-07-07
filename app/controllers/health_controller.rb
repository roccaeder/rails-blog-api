class HealthController < ApplicationController
  def health
    render json: { API: "OK" }, status: :ok
  end
end
