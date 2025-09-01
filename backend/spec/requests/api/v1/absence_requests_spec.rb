require 'rails_helper'

RSpec.describe 'Api::V1::AbsenceRequests', :request do
  let!(:user) { Fabricate(:user) }
  let!(:other_user) { Fabricate(:user) }
  let!(:manager) { Fabricate(:user) }
  let!(:subordinate) { Fabricate(:user_with_manager, manager: manager) }

  let(:auth_headers) do
    token = JsonWebToken.encode(user_id: user.id)
    api_headers.merge('Authorization' => "Bearer #{token}")
  end

  describe 'GET /api/v1/employees/:employee_id/absence_requests' do
    let!(:past_request) { Fabricate(:absence_request, user: user, start_date: 1.week.ago, end_date: 6.days.ago) }
    let!(:upcoming_request1) do
      Fabricate(:absence_request, user: user, start_date: 1.week.from_now, end_date: 10.days.from_now)
    end
    let!(:upcoming_request2) do
      Fabricate(:absence_request, user: user, start_date: 2.weeks.from_now, end_date: 16.days.from_now)
    end
    let!(:other_user_request) do
      Fabricate(:absence_request, user: other_user, start_date: 1.week.from_now, end_date: 10.days.from_now)
    end

    context 'when viewing own absence requests' do
      before do
        get "/api/v1/employees/#{user.id}/absence_requests", headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns upcoming absence requests only' do
        expect(json_response).to be_an(Array)
        expect(json_response.size).to eq(2)
      end

      it 'returns requests ordered by start_date' do
        start_dates = json_response.map { |req| Date.parse(req['start_date']) }
        expect(start_dates).to eq(start_dates.sort)
      end

      it 'returns absence request data' do
        request_data = json_response.first
        expect(request_data).to include(
          'id' => upcoming_request1.id,
          'start_date' => upcoming_request1.start_date.iso8601,
          'end_date' => upcoming_request1.end_date.iso8601,
          'reason' => upcoming_request1.reason,
          'status' => upcoming_request1.status
        )
      end

      it 'does not include past requests' do
        request_ids = json_response.pluck('id')
        expect(request_ids).not_to include(past_request.id)
      end

      it 'does not include other users requests' do
        request_ids = json_response.pluck('id')
        expect(request_ids).not_to include(other_user_request.id)
      end
    end

    context 'when manager views subordinate absence requests' do
      let(:manager_auth_headers) do
        token = JsonWebToken.encode(user_id: manager.id)
        api_headers.merge('Authorization' => "Bearer #{token}")
      end

      let!(:subordinate_request) do
        Fabricate(:absence_request, user: subordinate, start_date: 1.week.from_now, end_date: 10.days.from_now)
      end

      before do
        get "/api/v1/employees/#{subordinate.id}/absence_requests", headers: manager_auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns subordinate absence requests' do
        expect(json_response).to be_an(Array)
        expect(json_response.size).to eq(1)
        expect(json_response.first['id']).to eq(subordinate_request.id)
      end
    end

    context 'when trying to view other employee requests (not subordinate)' do
      it 'returns forbidden status' do
        get "/api/v1/employees/#{other_user.id}/absence_requests", headers: auth_headers
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        get '/api/v1/employees/999999/absence_requests', headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        get "/api/v1/employees/#{user.id}/absence_requests", headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        get "/api/v1/employees/#{user.id}/absence_requests", headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /api/v1/employees/:employee_id/absence_requests' do
    let(:valid_params) do
      {
        start_date: 1.week.from_now.to_date,
        end_date: 10.days.from_now.to_date,
        reason: 'Vacation time'
      }
    end

    context 'when creating own absence request' do
      it 'returns created status' do
        post "/api/v1/employees/#{user.id}/absence_requests",
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:created)
      end

      it 'creates a new absence request' do
        expect do
          post "/api/v1/employees/#{user.id}/absence_requests",
               params: valid_params,
               headers: auth_headers
        end.to change(AbsenceRequest, :count).by(1)
      end

      it 'creates absence request with correct attributes' do
        post "/api/v1/employees/#{user.id}/absence_requests",
             params: valid_params,
             headers: auth_headers

        absence_request = AbsenceRequest.last
        expect(absence_request.user).to eq(user)
        expect(absence_request.start_date).to eq(valid_params[:start_date])
        expect(absence_request.end_date).to eq(valid_params[:end_date])
        expect(absence_request.reason).to eq(valid_params[:reason])
        expect(absence_request.status).to eq('pending')
      end

      it 'returns the created absence request data' do
        post "/api/v1/employees/#{user.id}/absence_requests",
             params: valid_params,
             headers: auth_headers

        expect(json_response).to include(
          'start_date' => valid_params[:start_date].iso8601,
          'end_date' => valid_params[:end_date].iso8601,
          'reason' => valid_params[:reason],
          'status' => 'pending'
        )
      end
    end

    context 'when trying to create absence request for other user' do
      it 'returns forbidden status' do
        post "/api/v1/employees/#{other_user.id}/absence_requests",
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:forbidden)
      end

      it 'does not create an absence request' do
        expect do
          post "/api/v1/employees/#{other_user.id}/absence_requests",
               params: valid_params,
               headers: auth_headers
        end.not_to change(AbsenceRequest, :count)
      end
    end

    context 'with invalid parameters' do
      context 'when required fields are missing' do
        let(:invalid_params) { { reason: 'Vacation' } }

        it 'returns unprocessable entity status' do
          post "/api/v1/employees/#{user.id}/absence_requests",
               params: invalid_params,
               headers: auth_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post "/api/v1/employees/#{user.id}/absence_requests",
               params: invalid_params,
               headers: auth_headers
          expect(json_response['errors']).to include("Start date can't be blank")
          expect(json_response['errors']).to include("End date can't be blank")
        end

        it 'does not create an absence request' do
          expect do
            post "/api/v1/employees/#{user.id}/absence_requests",
                 params: invalid_params,
                 headers: auth_headers
          end.not_to change(AbsenceRequest, :count)
        end
      end

      context 'when end_date is before start_date' do
        let(:invalid_params) do
          {
            start_date: 1.week.from_now.to_date,
            end_date: 5.days.from_now.to_date,
            reason: 'Vacation time'
          }
        end

        it 'returns unprocessable entity status' do
          post "/api/v1/employees/#{user.id}/absence_requests",
               params: invalid_params,
               headers: auth_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post "/api/v1/employees/#{user.id}/absence_requests",
               params: invalid_params,
               headers: auth_headers
          expect(json_response['errors']).to include('End date must be after the start date')
        end
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        post '/api/v1/employees/999999/absence_requests',
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        post "/api/v1/employees/#{user.id}/absence_requests",
             params: valid_params,
             headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'PUT /api/v1/employees/:employee_id/absence_requests/:id' do
    let!(:absence_request) { Fabricate(:absence_request, user: subordinate, status: 'pending') }
    let(:manager_auth_headers) do
      token = JsonWebToken.encode(user_id: manager.id)
      api_headers.merge('Authorization' => "Bearer #{token}")
    end

    context 'when manager approves subordinate request' do
      before do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'approved' },
            headers: manager_auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates the absence request status' do
        absence_request.reload
        expect(absence_request.status).to eq('approved')
      end

      it 'returns updated absence request data' do
        expect(json_response).to include(
          'id' => absence_request.id,
          'status' => 'approved'
        )
      end
    end

    context 'when manager rejects subordinate request' do
      before do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'rejected' },
            headers: manager_auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'updates the absence request status' do
        absence_request.reload
        expect(absence_request.status).to eq('rejected')
      end
    end

    context 'when non-manager tries to update request' do
      it 'returns forbidden status' do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'approved' },
            headers: auth_headers
        expect(response).to have_http_status(:forbidden)
      end

      it 'does not update the absence request' do
        original_status = absence_request.status
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'approved' },
            headers: auth_headers
        absence_request.reload
        expect(absence_request.status).to eq(original_status)
      end
    end

    context 'with invalid status' do
      it 'returns internal server error for invalid enum value' do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'invalid_status' },
            headers: manager_auth_headers
        expect(response).to have_http_status(:internal_server_error)
      end
    end

    context 'with non-existent absence request' do
      it 'returns not found status' do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/999999",
            params: { status: 'approved' },
            headers: manager_auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        put '/api/v1/employees/999999/absence_requests/1',
            params: { status: 'approved' },
            headers: manager_auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'approved' },
            headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        put "/api/v1/employees/#{subordinate.id}/absence_requests/#{absence_request.id}",
            params: { status: 'approved' },
            headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
