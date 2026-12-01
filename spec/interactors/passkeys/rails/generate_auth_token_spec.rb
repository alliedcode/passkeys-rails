RSpec.describe PasskeysRails::GenerateAuthToken do
  let(:call) { described_class.call agent: }

  context "with an agent" do
    let(:agent) { create(:agent) }

    it "returns a properly encoded JWT" do
      result = call
      expect(result).to be_success

      token = result.auth_token
      expect(token).to be_a String

      payload, = JWT.decode(token, PasskeysRails.auth_token_secret, true, { algorithm: PasskeysRails.auth_token_algorithm })

      expect(payload['agent_id']).to eq agent.id
      expect(payload['exp']).to be_present
      expect(Time.zone.at(payload['exp'])).to be_future
    end
  end

  context "when auth_token_expires_in is 0" do
    let(:agent) { create(:agent) }

    before { PasskeysRails.config.auth_token_expires_in = 0 }

    it "returns a JWT without an expiration" do
      result = call
      expect(result).to be_success

      payload, = JWT.decode(result.auth_token, PasskeysRails.auth_token_secret, true, { algorithm: PasskeysRails.auth_token_algorithm })

      expect(payload['agent_id']).to eq agent.id
      expect(payload).not_to have_key('exp')
    end
  end
end
