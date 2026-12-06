# frozen_string_literal: true

module JobNotifier
  STREAM = :jobs
  SILENCED = :job_notifier_silenced

  # Mutes toasts for the block — per thread, so a Sidekiq worker silences only its own
  # job. Used by SilentJobMiddleware for scheduled runs, which nobody is watching.
  # Frame replaces, refreshes and events still go out, so an open tab stays current.
  def self.silence
    previous = ActiveSupport::IsolatedExecutionState[SILENCED]
    ActiveSupport::IsolatedExecutionState[SILENCED] = true
    yield
  ensure
    ActiveSupport::IsolatedExecutionState[SILENCED] = previous
  end

  def self.toast(user, message:, type:)
    return if ActiveSupport::IsolatedExecutionState[SILENCED]

    Turbo::StreamsChannel.broadcast_append_to(
      [user, STREAM],
      target: "toasts",
      partial: "shared/toast",
      locals: { message: message, type: type }
    )
  end

  def self.event(user, name:)
    Turbo::StreamsChannel.broadcast_append_to(
      [user, STREAM],
      target: "job_events",
      partial: "shared/job_event",
      locals: { name: name }
    )
  end

  # Renders on the user's clock — jobs have no request zone, and the partials show
  # local times. Reports compute lazily, so anything they derive from Time.zone
  # during the render lands in this zone too. The target is swapped by default;
  # `method: :morph` morphs it instead (turbo_stream.replace's option of the same name),
  # so a scrolled list keeps its position.
  def self.replace(user, target:, partial:, locals:, method: nil)
    Time.use_zone(user.local_time_zone) do
      Turbo::StreamsChannel.broadcast_replace_to(
        [user, STREAM],
        target: target,
        partial: partial,
        locals: locals,
        attributes: { method: method }
      )
    end
  end

  def self.refresh(user, scope:)
    Turbo::StreamsChannel.broadcast_refresh_to([user, scope])
  end
end
