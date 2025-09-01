module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request

      def login
        user = User.find_by!(email: params[:email])

        if user.authenticate(params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render_success({
            token: token,
            user: ActiveModelSerializers::SerializableResource.new(user, serializer: UserSerializer)
          })
        else
          render_unauthorized('Invalid credentials')
        end
      end

      def register
        user = User.new(user_params)
        user.save!
        
        token = JsonWebToken.encode(user_id: user.id)
        render_success({
          token: token,
          user: ActiveModelSerializers::SerializableResource.new(user, serializer: UserSerializer)
        }, status: :created)
      end

      private

      def user_params
        params.permit(:email, :password, :first_name, :last_name, :department, :position, :phone, :hire_date)
      end
    end
  end
end
