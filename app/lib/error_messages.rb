# frozen_string_literal: true

# User-facing messages for rescued exceptions (ErrorHandler).
module ErrorMessages
  # RecordNotFound#message embeds the SQL (`… [WHERE "x"."id" = $1 …]`), so it never reaches the user. Name the model
  # instead: "User not found".
  def self.not_found(error)
    model = error.model&.safe_constantize
    "#{model.respond_to?(:model_name) ? model.model_name.human : 'Record'} not found"
  end
end
