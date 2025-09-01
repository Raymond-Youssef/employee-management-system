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
                           user: UserSerializer.attributes_only(user)
                         })
        else
          render_unauthorized('Invalid credentials')
        end
      end

      def register
        user = User.create!(user_params)

        token = JsonWebToken.encode(user_id: user.id)
        render_success({ token:, user: UserSerializer.attributes_only(user) }, status: :created)
      end

      private

      def user_params
        params.permit(:email, :password, :first_name, :last_name, :department, :position, :phone, :hire_date)
      end
    end
  end
end
