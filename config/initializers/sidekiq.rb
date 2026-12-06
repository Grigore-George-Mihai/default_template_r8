sidekiq_config = { url: ENV.fetch("REDIS_SIDEKIQ_URL", "redis://localhost:6379/1") }

# A job enqueued with `set(silent: true)` (a custom key Sidekiq keeps in the payload) runs with its toasts muted — for
# scheduled runs nobody is watching. Defined here rather than under app/ because the server chain is built at boot,
# before autoloading is allowed.
class SilentJobMiddleware
  include Sidekiq::ServerMiddleware

  def call(_job, payload, _queue, &)
    payload["silent"] ? JobNotifier.silence(&) : yield
  end
end

Sidekiq.configure_server do |config|
  config.redis = sidekiq_config

  config.concurrency = ENV.fetch("SIDEKIQ_CONCURRENCY", 5).to_i
  config.queues = %w[critical default mailers maintenance]

  config.server_middleware { |chain| chain.add SilentJobMiddleware }
end

Sidekiq.configure_client do |config|
  config.redis = sidekiq_config
end
