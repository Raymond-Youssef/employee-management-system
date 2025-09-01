require 'rails_helper'

RSpec.describe 'Api::V1::Auth', :request do
  describe 'POST /api/v1/auth/login' do
    let!(:user) { Fabricate(:user, email: 'test@example.com', password: 'password123') }

    context 'with valid credentials' do
      before do
        post '/api/v1/auth/login',
             params: { email: user.email, password: 'password123' },
             headers: api_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns a JWT token' do
        expect(json_response['token']).to be_present
      end

      it 'returns user data' do
        expect(json_response['user']).to include(
          'id' => user.id,
          'email' => user.email
        )
      end

      it 'returns a valid JWT token' do
        decoded_token = JsonWebToken.decode(json_response['token'])
        expect(decoded_token[:user_id]).to eq(user.id)
      end
    end

    context 'with invalid password' do
      before do
        post '/api/v1/auth/login',
             params: { email: user.email, password: 'wrongpassword' },
             headers: api_headers
      end

      it 'returns unauthorized status' do
        expect(response).to have_http_status(:unauthorized)
      end

      it 'returns error message' do
        expect(json_response['error']).to eq('Invalid credentials')
      end
    end

    context 'with non-existent email' do
      before do
        post '/api/v1/auth/login',
             params: { email: 'nonexistent@example.com', password: 'password123' },
             headers: api_headers
      end

      it 'returns not found status' do
        expect(response).to have_http_status(:not_found)
      end

      it 'returns error message' do
        expect(json_response['error']).to include("Couldn't find User")
      end
    end

    context 'with missing parameters' do
      it 'raises error when email is missing' do
        post '/api/v1/auth/login', params: { password: 'password123' }, headers: api_headers
        expect(response).to have_http_status(:not_found)
      end

      it 'returns unauthorized when password is missing' do
        post '/api/v1/auth/login', params: { email: user.email }, headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /api/v1/auth/register' do
    let(:valid_params) do
      {
        email: 'newuser@example.com',
        password: 'password123',
        first_name: 'John',
        last_name: 'Doe',
        department: 'Engineering',
        position: 'Developer'
      }
    end

    context 'with valid parameters' do
      it 'returns created status' do
        post '/api/v1/auth/register', params: valid_params, headers: api_headers
        expect(response).to have_http_status(:created)
      end

      it 'creates a new user' do
        expect do
          post '/api/v1/auth/register', params: valid_params, headers: api_headers
        end.to change(User, :count).by(1)
      end

      it 'returns a JWT token' do
        post '/api/v1/auth/register', params: valid_params, headers: api_headers
        expect(json_response['token']).to be_present
      end

      it 'returns user data' do
        post '/api/v1/auth/register', params: valid_params, headers: api_headers
        expect(json_response['user']).to include(
          'email' => 'newuser@example.com'
        )
      end

      it 'returns a valid JWT token' do
        post '/api/v1/auth/register', params: valid_params, headers: api_headers
        decoded_token = JsonWebToken.decode(json_response['token'])
        user = User.find_by(email: 'newuser@example.com')
        expect(decoded_token[:user_id]).to eq(user.id)
      end
    end

    context 'with invalid parameters' do
      context 'when email is already taken' do
        let!(:existing_user) { Fabricate(:user, email: 'existing@example.com') }

        it 'returns unprocessable entity status' do
          post '/api/v1/auth/register', params: valid_params.merge(email: 'existing@example.com'), headers: api_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post '/api/v1/auth/register', params: valid_params.merge(email: 'existing@example.com'), headers: api_headers
          expect(json_response['errors']).to include('Email has already been taken')
        end

        it 'does not create a new user' do
          expect do
            post '/api/v1/auth/register', params: valid_params.merge(email: 'existing@example.com'),
                                          headers: api_headers
          end.not_to change(User, :count)
        end
      end

      context 'when required fields are missing' do
        it 'returns unprocessable entity status' do
          post '/api/v1/auth/register', params: { email: 'test@example.com', password: 'password123' },
                                        headers: api_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post '/api/v1/auth/register', params: { email: 'test@example.com', password: 'password123' },
                                        headers: api_headers
          expect(json_response['errors']).to include("First name can't be blank")
          expect(json_response['errors']).to include("Last name can't be blank")
        end
      end

      context 'when password is missing' do
        it 'returns unprocessable entity status' do
          post '/api/v1/auth/register', params: valid_params.except(:password), headers: api_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post '/api/v1/auth/register', params: valid_params.except(:password), headers: api_headers
          expect(json_response['errors']).to include("Password can't be blank")
        end
      end
    end

    context 'with additional optional parameters' do
      let(:params_with_optional) do
        valid_params.merge(
          phone: '555-1234',
          hire_date: '2024-01-01'
        )
      end

      it 'creates user with optional fields' do
        post '/api/v1/auth/register', params: params_with_optional, headers: api_headers
        user = User.find_by(email: 'newuser@example.com')
        expect(user.phone).to eq('555-1234')
        expect(user.hire_date).to eq(Date.parse('2024-01-01'))
      end
    end
  end
end
