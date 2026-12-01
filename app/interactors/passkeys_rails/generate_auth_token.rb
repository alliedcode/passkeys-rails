module PasskeysRails
  class GenerateAuthToken
    include Interactor

    delegate :agent, to: :context

    def call
      context.auth_token = generate_auth_token
    end

    private

    def generate_auth_token
      JWT.encode(jwt_payload,
                 PasskeysRails.auth_token_secret,
                 PasskeysRails.auth_token_algorithm)
    end

    def jwt_payload
      expires_in = PasskeysRails.auth_token_expires_in

      payload = { agent_id: agent.id }
      payload[:exp] = (Time.current + expires_in).to_i unless expires_in&.zero?
      payload
    end
  end
end
