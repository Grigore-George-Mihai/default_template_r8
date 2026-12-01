# frozen_string_literal: true

# Asserts the shared inline field error on a parsed page (response.parsed_body): the named field carries
# .field-input-invalid and its message renders right under it (FieldErrorStyling#field_error).
RSpec::Matchers.define :have_field_error do |name, message|
  match do |body|
    field = body.at_css("[name='#{name}']")
    field && field["class"].to_s.split.include?("field-input-invalid") && field.next_element&.text == message
  end

  failure_message do |body|
    field = body.at_css("[name='#{name}']")
    "expected #{name} to be flagged invalid with #{message.inspect} under it, " \
      "got class=#{field&.[]('class').inspect}, next=#{field&.next_element&.text.inspect}"
  end
end

RSpec.configure do |config|
  config.include ActiveSupport::Testing::TimeHelpers
end
