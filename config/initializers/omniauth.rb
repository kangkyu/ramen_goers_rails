# Google sign-in is offered only when these are set; see .env.example
Rails.application.config.x.google_sign_in =
  ENV["GOOGLE_CLIENT_ID"].present? && ENV["GOOGLE_CLIENT_SECRET"].present?

if Rails.application.config.x.google_sign_in || Rails.env.test?
  Rails.application.config.middleware.use OmniAuth::Builder do
    provider :google_oauth2, ENV["GOOGLE_CLIENT_ID"], ENV["GOOGLE_CLIENT_SECRET"], prompt: "select_account"
  end
  OmniAuth.config.logger = Rails.logger
  # Show our own message instead of raising in development
  OmniAuth.config.on_failure = ->(env) { OmniAuth::FailureEndpoint.new(env).redirect_to_failure }
end
