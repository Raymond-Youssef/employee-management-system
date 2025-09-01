require 'rails_helper'

RSpec.describe JsonWebToken do
  describe '.encode' do
    let(:payload) { { user_id: 123 } }

    it 'returns a JWT token string' do
      token = described_class.encode(payload)
      expect(token).to be_a(String)
      expect(token.split('.').count).to eq(3) # JWT has 3 parts separated by dots
    end

    it 'includes the payload in the token' do
      token = described_class.encode(payload)
      decoded = JWT.decode(token, described_class::SECRET_KEY)[0]
      expect(decoded['user_id']).to eq(123)
    end

    it 'sets expiration to 24 hours from now by default' do
      freeze_time = Time.current
      allow(Time).to receive(:current).and_return(freeze_time)
      
      token = described_class.encode(payload)
      decoded = JWT.decode(token, described_class::SECRET_KEY)[0]
      
      expected_exp = (freeze_time + 24.hours).to_i
      expect(decoded['exp']).to eq(expected_exp)
    end

    it 'allows custom expiration time' do
      custom_exp = 1.hour.from_now
      token = described_class.encode(payload, custom_exp)
      decoded = JWT.decode(token, described_class::SECRET_KEY)[0]
      
      expect(decoded['exp']).to eq(custom_exp.to_i)
    end

    it 'preserves all payload keys' do
      complex_payload = {
        user_id: 123,
        email: 'test@example.com',
        roles: ['admin', 'user'],
        metadata: { login_time: Time.current.to_i }
      }
      
      token = described_class.encode(complex_payload)
      decoded = JWT.decode(token, described_class::SECRET_KEY)[0]
      
      expect(decoded['user_id']).to eq(123)
      expect(decoded['email']).to eq('test@example.com')
      expect(decoded['roles']).to eq(['admin', 'user'])
      expect(decoded['metadata']).to eq({ 'login_time' => complex_payload[:metadata][:login_time] })
    end
  end

  describe '.decode' do
    let(:payload) { { user_id: 123, email: 'test@example.com' } }
    let(:token) { described_class.encode(payload) }

    it 'returns a HashWithIndifferentAccess' do
      decoded = described_class.decode(token)
      expect(decoded).to be_a(ActiveSupport::HashWithIndifferentAccess)
    end

    it 'correctly decodes the payload' do
      decoded = described_class.decode(token)
      expect(decoded[:user_id]).to eq(123)
      expect(decoded['user_id']).to eq(123) # Can access with string or symbol
      expect(decoded[:email]).to eq('test@example.com')
    end

    it 'allows access with both string and symbol keys' do
      decoded = described_class.decode(token)
      expect(decoded[:user_id]).to eq(decoded['user_id'])
      expect(decoded[:email]).to eq(decoded['email'])
    end

    context 'with expired token' do
      let(:expired_token) { described_class.encode(payload, 1.hour.ago) }

      it 'raises JWT::ExpiredSignature error' do
        expect { described_class.decode(expired_token) }.to raise_error(JWT::ExpiredSignature)
      end
    end

    context 'with invalid token' do
      it 'raises JWT::DecodeError for malformed token' do
        expect { described_class.decode('invalid.token') }.to raise_error(JWT::DecodeError)
      end

      it 'raises JWT::DecodeError for nil token' do
        expect { described_class.decode(nil) }.to raise_error(JWT::DecodeError)
      end

      it 'raises JWT::DecodeError for empty string' do
        expect { described_class.decode('') }.to raise_error(JWT::DecodeError)
      end
    end

    context 'with tampered token' do
      it 'raises JWT error when signature is invalid' do
        parts = token.split('.')
        tampered_token = "#{parts[0]}.#{parts[1]}.tampered_signature"
        expect { described_class.decode(tampered_token) }.to raise_error(JWT::DecodeError)
      end

      it 'raises error when payload is modified' do
        parts = token.split('.')
        modified_payload = Base64.urlsafe_encode64('{"user_id":999}', padding: false)
        tampered_token = "#{parts[0]}.#{modified_payload}.#{parts[2]}"
        expect { described_class.decode(tampered_token) }.to raise_error(JWT::VerificationError)
      end
    end

    context 'with token signed with different secret' do
      it 'raises JWT::VerificationError' do
        wrong_secret_token = JWT.encode(payload, 'wrong_secret')
        expect { described_class.decode(wrong_secret_token) }.to raise_error(JWT::VerificationError)
      end
    end
  end

  describe 'round trip encoding and decoding' do
    let(:original_payload) do
      {
        user_id: 456,
        email: 'user@example.com',
        roles: ['editor'],
        created_at: Time.current.to_i
      }
    end

    it 'preserves data through encode and decode cycle' do
      token = described_class.encode(original_payload)
      decoded = described_class.decode(token)
      
      expect(decoded[:user_id]).to eq(original_payload[:user_id])
      expect(decoded[:email]).to eq(original_payload[:email])
      expect(decoded[:roles]).to eq(original_payload[:roles])
      expect(decoded[:created_at]).to eq(original_payload[:created_at])
    end
  end

  describe 'SECRET_KEY' do
    it 'uses Rails credentials or fallback' do
      expect(described_class::SECRET_KEY).not_to be_nil
      expect(described_class::SECRET_KEY).not_to be_empty
    end

    it 'is consistent across calls' do
      token1 = described_class.encode({ data: 'test' })
      token2 = described_class.encode({ data: 'test' })
      
      # Both should decode with the same secret
      expect { described_class.decode(token1) }.not_to raise_error
      expect { described_class.decode(token2) }.not_to raise_error
    end
  end
end