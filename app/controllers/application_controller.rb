class ApplicationController < ActionController::API
  def route_not_found
    render json: {
      status: 404,
      error: "Not Found",
      message: "The endpoint you requested does not exist."
    }, status: :not_found
  end
end
