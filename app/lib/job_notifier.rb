# frozen_string_literal: true

# Sends a Sidekiq job's results to open pages over ActionCable (Redis):
#
# - toast(user, …) appends shared/_toast to #toasts on every page the user has open (the layout subscribes to
#   [user, :jobs]).
# - refresh(stream) makes every page subscribed to that stream (`turbo_stream_from <stream>`) reload itself and morph
#   in the new HTML.
module JobNotifier
  STREAM = :jobs

  def self.toast(user, message:, type:)
    return unless user

    Turbo::StreamsChannel.broadcast_append_to(
      [user, STREAM], target: "toasts", partial: "shared/toast", locals: { message: message, type: type }
    )
  end

  def self.refresh(*streamables) = Turbo::StreamsChannel.broadcast_refresh_to(*streamables)
end
