require 'rails_helper'

RSpec.describe 'Api::V1::Employees', :request do
  let!(:current_user) { Fabricate(:user) }
  let!(:other_user) { Fabricate(:user) }
  let!(:manager) { Fabricate(:user) }
  let!(:subordinate) { Fabricate(:user_with_manager, manager: manager) }

  let(:auth_headers) do
    token = JsonWebToken.encode(user_id: current_user.id)
    api_headers.merge('Authorization' => "Bearer #{token}")
  end

  describe 'GET /api/v1/employees' do
    context 'with authentication' do
      before do
        get '/api/v1/employees', headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns all employees' do
        expect(json_response).to be_an(Array)
        expect(json_response.size).to eq(User.count)
      end

      it 'returns basic user data without sensitive information' do
        user_data = json_response.find { |u| u['id'] == current_user.id }
        expect(user_data).to include(
          'id' => current_user.id,
          'email' => current_user.email,
          'first_name' => current_user.first_name,
          'last_name' => current_user.last_name,
          'department' => current_user.department,
          'position' => current_user.position
        )
      end

      it 'does not include sensitive data by default' do
        user_data = json_response.find { |u| u['id'] == current_user.id }
        expect(user_data['salary']).to be false
        expect(user_data['phone']).to be false
        expect(user_data['address']).to be false
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        get '/api/v1/employees', headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        get '/api/v1/employees', headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /api/v1/employees/:id' do
    context 'when viewing own profile' do
      before do
        get "/api/v1/employees/#{current_user.id}", headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns user data with sensitive information' do
        expect(json_response).to include(
          'id' => current_user.id,
          'email' => current_user.email,
          'first_name' => current_user.first_name,
          'last_name' => current_user.last_name
        )
      end

      it 'includes sensitive data when viewing own profile' do
        expect(json_response).to have_key('salary') if current_user.salary.present?
        expect(json_response).to have_key('phone') if current_user.phone.present?
        expect(json_response).to have_key('address') if current_user.address.present?
      end
    end

    context 'when manager views subordinate' do
      let(:manager_auth_headers) do
        token = JsonWebToken.encode(user_id: manager.id)
        api_headers.merge('Authorization' => "Bearer #{token}")
      end

      before do
        get "/api/v1/employees/#{subordinate.id}", headers: manager_auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns subordinate data' do
        expect(json_response).to include(
          'id' => subordinate.id,
          'email' => subordinate.email,
          'first_name' => subordinate.first_name,
          'last_name' => subordinate.last_name
        )
      end

      it 'includes sensitive data when manager views subordinate' do
        expect(json_response).to have_key('salary') if subordinate.salary.present?
        expect(json_response).to have_key('phone') if subordinate.phone.present?
        expect(json_response).to have_key('address') if subordinate.address.present?
      end
    end

    context 'when viewing other employee (not subordinate)' do
      before do
        get "/api/v1/employees/#{other_user.id}", headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns basic user data' do
        expect(json_response).to include(
          'id' => other_user.id,
          'email' => other_user.email,
          'first_name' => other_user.first_name,
          'last_name' => other_user.last_name
        )
      end

      it 'does not include sensitive data when viewing other employee' do
        expect(json_response['salary']).to be false
        expect(json_response['phone']).to be false
        expect(json_response['address']).to be false
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        get '/api/v1/employees/999999', headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end

      it 'returns error message' do
        get '/api/v1/employees/999999', headers: auth_headers
        expect(json_response['error']).to include("Couldn't find User")
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        get "/api/v1/employees/#{current_user.id}", headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /api/v1/profile' do
    context 'with authentication' do
      before do
        get '/api/v1/profile', headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns current user data' do
        expect(json_response).to include(
          'id' => current_user.id,
          'email' => current_user.email,
          'first_name' => current_user.first_name,
          'last_name' => current_user.last_name,
          'full_name' => current_user.full_name,
          'department' => current_user.department,
          'position' => current_user.position
        )
      end

      it 'includes all sensitive data for current user' do
        expect(json_response).to have_key('salary') if current_user.salary.present?
        expect(json_response).to have_key('phone') if current_user.phone.present?
        expect(json_response).to have_key('address') if current_user.address.present?
        expect(json_response).to have_key('hire_date') if current_user.hire_date.present?
        expect(json_response).to have_key('manager_id') if current_user.manager_id.present?
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        get '/api/v1/profile', headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        get '/api/v1/profile', headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'PUT /api/v1/employees/:id' do
    let(:update_params) do
      {
        first_name: 'Updated',
        last_name: 'Name',
        department: 'Updated Department',
        position: 'Updated Position',
        phone: '555-0123',
        salary: 75_000,
        address: '123 Updated St'
      }
    end

    context 'when updating own profile' do
      before do
        put "/api/v1/employees/#{current_user.id}",
            params: update_params,
            headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates the user data' do
        current_user.reload
        expect(current_user.first_name).to eq('Updated')
        expect(current_user.last_name).to eq('Name')
        expect(current_user.department).to eq('Updated Department')
        expect(current_user.position).to eq('Updated Position')
      end

      it 'returns updated user data with sensitive information' do
        expect(json_response).to include(
          'id' => current_user.id,
          'first_name' => 'Updated',
          'last_name' => 'Name',
          'department' => 'Updated Department',
          'position' => 'Updated Position'
        )
      end

      it 'includes sensitive data in response' do
        expect(json_response).to have_key('salary')
        expect(json_response).to have_key('phone')
        expect(json_response).to have_key('address')
      end
    end

    context 'when manager updates subordinate' do
      let(:manager_auth_headers) do
        token = JsonWebToken.encode(user_id: manager.id)
        api_headers.merge('Authorization' => "Bearer #{token}")
      end

      before do
        put "/api/v1/employees/#{subordinate.id}",
            params: update_params,
            headers: manager_auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates the subordinate data' do
        subordinate.reload
        expect(subordinate.first_name).to eq('Updated')
        expect(subordinate.last_name).to eq('Name')
        expect(subordinate.department).to eq('Updated Department')
      end
    end

    context 'when trying to update other employee (not subordinate)' do
      it 'returns forbidden status' do
        put "/api/v1/employees/#{other_user.id}",
            params: update_params,
            headers: auth_headers
        expect(response).to have_http_status(:forbidden)
      end

      it 'does not update the other user' do
        original_name = other_user.first_name
        put "/api/v1/employees/#{other_user.id}",
            params: update_params,
            headers: auth_headers
        other_user.reload
        expect(other_user.first_name).to eq(original_name)
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) { { first_name: '' } }

      it 'returns unprocessable entity status' do
        put "/api/v1/employees/#{current_user.id}",
            params: invalid_params,
            headers: auth_headers
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'returns validation errors' do
        put "/api/v1/employees/#{current_user.id}",
            params: invalid_params,
            headers: auth_headers
        expect(json_response['errors']).to be_present
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        put '/api/v1/employees/999999',
            params: update_params,
            headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        put "/api/v1/employees/#{current_user.id}",
            params: update_params,
            headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with partial update' do
      let(:partial_params) { { first_name: 'PartialUpdate' } }

      before do
        put "/api/v1/employees/#{current_user.id}",
            params: partial_params,
            headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates only specified fields' do
        original_last_name = current_user.last_name
        current_user.reload
        expect(current_user.first_name).to eq('PartialUpdate')
        expect(current_user.last_name).to eq(original_last_name)
      end
    end
  end

  describe 'PATCH /api/v1/employees/:id' do
    let(:patch_params) { { department: 'Patched Department' } }

    context 'with authentication' do
      before do
        patch "/api/v1/employees/#{current_user.id}",
              params: patch_params,
              headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates the specified field' do
        current_user.reload
        expect(current_user.department).to eq('Patched Department')
      end

      it 'returns updated user data' do
        expect(json_response).to include(
          'id' => current_user.id,
          'department' => 'Patched Department'
        )
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        patch "/api/v1/employees/#{current_user.id}",
              params: patch_params,
              headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
