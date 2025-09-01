require 'rails_helper'

RSpec.describe 'Api::V1::Feedbacks', :request do
  let!(:user) { Fabricate(:user) }
  let!(:other_user) { Fabricate(:user) }
  let!(:manager) { Fabricate(:user) }
  let!(:subordinate) { Fabricate(:user_with_manager, manager: manager) }

  let(:auth_headers) do
    token = JsonWebToken.encode(user_id: user.id)
    api_headers.merge('Authorization' => "Bearer #{token}")
  end

  describe 'GET /api/v1/employees/:employee_id/feedbacks' do
    let!(:feedback1) { Fabricate(:feedback, employee: user, author: manager, content: 'First feedback') }
    let!(:feedback2) { Fabricate(:feedback, employee: user, author: other_user, content: 'Second feedback') }
    let!(:feedback3) { Fabricate(:feedback, employee: user, author: subordinate, content: 'Third feedback') }
    let!(:other_employee_feedback) { Fabricate(:feedback, employee: other_user, author: user, content: 'Other feedback') }

    context 'when viewing employee feedbacks' do
      before do
        get "/api/v1/employees/#{user.id}/feedbacks", headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns all feedbacks for the employee' do
        expect(json_response).to be_an(Array)
        expect(json_response.size).to eq(3)
      end

      it 'returns feedbacks in recent order (desc by created_at)' do
        feedback_ids = json_response.pluck('id')
        # The most recently created should be first
        expect(feedback_ids).to eq([feedback3.id, feedback2.id, feedback1.id])
      end

      it 'returns feedback data with author information' do
        feedback_data = json_response.find { |f| f['id'] == feedback1.id }
        expect(feedback_data).to include(
          'id' => feedback1.id,
          'content' => feedback1.content,
          'created_at' => feedback1.created_at.iso8601(3),
          'updated_at' => feedback1.updated_at.iso8601(3)
        )
        expect(feedback_data['author']).to include(
          'id' => manager.id,
          'email' => manager.email,
          'first_name' => manager.first_name,
          'last_name' => manager.last_name
        )
      end

      it 'does not include feedbacks for other employees' do
        feedback_ids = json_response.pluck('id')
        expect(feedback_ids).not_to include(other_employee_feedback.id)
      end
    end

    context 'when viewing other employee feedbacks' do
      before do
        get "/api/v1/employees/#{other_user.id}/feedbacks", headers: auth_headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(:success)
      end

      it 'returns only feedbacks for the specified employee' do
        expect(json_response).to be_an(Array)
        expect(json_response.size).to eq(1)
        expect(json_response.first['id']).to eq(other_employee_feedback.id)
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        get '/api/v1/employees/999999/feedbacks', headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        get "/api/v1/employees/#{user.id}/feedbacks", headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        get "/api/v1/employees/#{user.id}/feedbacks", headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /api/v1/employees/:employee_id/feedbacks' do
    let(:valid_params) do
      {
        content: 'Great work on the project! Your attention to detail was impressive.'
      }
    end

    context 'when creating feedback for employee' do
      it 'returns created status' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:created)
      end

      it 'creates a new feedback' do
        expect do
          post "/api/v1/employees/#{other_user.id}/feedbacks",
               params: valid_params,
               headers: auth_headers
        end.to change(Feedback, :count).by(1)
      end

      it 'creates feedback with correct attributes' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params,
             headers: auth_headers
        
        feedback = Feedback.last
        expect(feedback.employee).to eq(other_user)
        expect(feedback.author).to eq(user)
        expect(feedback.content).to eq(valid_params[:content])
      end

      it 'returns the created feedback data' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params,
             headers: auth_headers
        
        expect(json_response).to include(
          'content' => valid_params[:content]
        )
        expect(json_response['author']).to include(
          'id' => user.id,
          'email' => user.email
        )
      end
    end

    context 'when creating feedback for self' do
      it 'returns created status' do
        post "/api/v1/employees/#{user.id}/feedbacks",
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:created)
      end

      it 'allows self-feedback creation' do
        expect do
          post "/api/v1/employees/#{user.id}/feedbacks",
               params: valid_params,
               headers: auth_headers
        end.to change(Feedback, :count).by(1)
        
        feedback = Feedback.last
        expect(feedback.employee).to eq(user)
        expect(feedback.author).to eq(user)
      end
    end

    context 'with AI polishing enabled' do
      let(:polished_content) { 'Polished: Great work on the project! Your attention to detail was impressive.' }
      let(:polish_service) { instance_double(PolishText) }

      before do
        allow(PolishText).to receive(:new).with(valid_params[:content]).and_return(polish_service)
        allow(polish_service).to receive(:call).and_return(polished_content)
      end

      it 'returns created status' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: true),
             headers: auth_headers
        expect(response).to have_http_status(:created)
      end

      it 'creates feedback with polished content' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: true),
             headers: auth_headers
        
        feedback = Feedback.last
        expect(feedback.content).to eq(polished_content)
      end

      it 'calls the PolishText service' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: true),
             headers: auth_headers
        
        expect(PolishText).to have_received(:new).with(valid_params[:content])
        expect(polish_service).to have_received(:call)
      end

      it 'returns feedback with polished content' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: true),
             headers: auth_headers
        
        expect(json_response['content']).to eq(polished_content)
      end
    end

    context 'without AI polishing' do
      it 'creates feedback with original content' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: false),
             headers: auth_headers
        
        feedback = Feedback.last
        expect(feedback.content).to eq(valid_params[:content])
      end

      it 'does not call the PolishText service' do
        expect(PolishText).not_to receive(:new)
        
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params.merge(polish_with_ai: false),
             headers: auth_headers
      end
    end

    context 'with invalid parameters' do
      context 'when content is missing' do
        let(:invalid_params) { { content: '' } }

        it 'returns unprocessable entity status' do
          post "/api/v1/employees/#{other_user.id}/feedbacks",
               params: invalid_params,
               headers: auth_headers
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'returns validation errors' do
          post "/api/v1/employees/#{other_user.id}/feedbacks",
               params: invalid_params,
               headers: auth_headers
          expect(json_response['errors']).to include("Content can't be blank")
        end

        it 'does not create a feedback' do
          expect do
            post "/api/v1/employees/#{other_user.id}/feedbacks",
                 params: invalid_params,
                 headers: auth_headers
          end.not_to change(Feedback, :count)
        end
      end

      context 'when content is nil' do
        let(:invalid_params) { {} }

        it 'returns unprocessable entity status' do
          post "/api/v1/employees/#{other_user.id}/feedbacks",
               params: invalid_params,
               headers: auth_headers
          expect(response).to have_http_status(:unprocessable_content)
        end
      end
    end

    context 'with non-existent employee' do
      it 'returns not found status' do
        post '/api/v1/employees/999999/feedbacks',
             params: valid_params,
             headers: auth_headers
        expect(response).to have_http_status(:not_found)
      end

      it 'does not create a feedback' do
        expect do
          post '/api/v1/employees/999999/feedbacks',
               params: valid_params,
               headers: auth_headers
        end.not_to change(Feedback, :count)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized status' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params,
             headers: api_headers
        expect(response).to have_http_status(:unauthorized)
      end

      it 'does not create a feedback' do
        expect do
          post "/api/v1/employees/#{other_user.id}/feedbacks",
               params: valid_params,
               headers: api_headers
        end.not_to change(Feedback, :count)
      end
    end

    context 'with invalid token' do
      let(:invalid_auth_headers) do
        api_headers.merge('Authorization' => 'Bearer invalid_token')
      end

      it 'returns unauthorized status' do
        post "/api/v1/employees/#{other_user.id}/feedbacks",
             params: valid_params,
             headers: invalid_auth_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end