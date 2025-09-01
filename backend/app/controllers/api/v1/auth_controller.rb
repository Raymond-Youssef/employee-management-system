module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request

      def login
        user = User.find_by!(email: params[:email])

        if user.authenticate(params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render_success({
                           token:,
                           user: serialize_user(user)
                         })
        else
          render_unauthorized('Invalid credentials')
        end
      end

      def register
        user = User.create!(user_params)

        token = JsonWebToken.encode(user_id: user.id)
        render_success({ token:, user: serialize_user(user) }, status: :created)
      end

      private

      def user_params
        params.permit(:email, :password, :first_name, :last_name, :department, :position, :phone, :hire_date)
      end

      def serialize_user(user)
        UserSerializer.new(user).serializable_hash[:data][:attributes]
      end
    end
  end
end
