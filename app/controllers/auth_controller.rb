# app/controllers/auth_controller.rb
class AuthController < ApplicationController
  def create
    name = params[:name]
    token = JwtService.encode({ name: name }, 10.minutes.from_now)
    render json: { token: token }
  end
end
