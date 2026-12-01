# frozen_string_literal: true

# Form builder extensions for the .field-* classes in app/assets/tailwind/inputs.css.
module FormBuilderExtensions
  # A field rendered with class "field-input" gains "field-input-invalid" when the form's object has errors on it, and
  # f.field_error(:attr) renders the message under it.
  module FieldErrorStyling
    %i[text_field email_field password_field number_field date_field datetime_local_field
       search_field textarea file_field].each do |helper|
      define_method(helper) do |method, options = {}|
        super(method, with_invalid_class(method, options))
      end
    end

    def select(method, choices = nil, options = {}, html_options = {}, &)
      super(method, choices, options, with_invalid_class(method, html_options), &)
    end

    def time_zone_select(method, priority_zones = nil, options = {}, html_options = {})
      super(method, priority_zones, options, with_invalid_class(method, html_options))
    end

    def field_error(method)
      message = field_errors_on(method)&.first
      @template.tag.p(message, class: "field-error") if message
    end

    private

    def with_invalid_class(method, options)
      return options unless field_errors_on(method).present? && options[:class].to_s.split.include?("field-input")

      options.merge(class: @template.token_list(options[:class], "field-input-invalid"))
    end

    def field_errors_on(method)
      object.errors[method] if object.respond_to?(:errors)
    end
  end

  # The server owns validation: model forms re-render with their errors, so native browser popups (from required / min /
  # step) must not pre-empt them.
  module ServerSideValidation
    def form_with(model: false, **options, &)
      options[:html] = { novalidate: true, **options.fetch(:html, {}) } if model
      super
    end
  end
end

ActiveSupport.on_load(:action_view) do
  ActionView::Helpers::FormBuilder.prepend(FormBuilderExtensions::FieldErrorStyling)
  prepend(FormBuilderExtensions::ServerSideValidation)

  # FieldErrorStyling styles invalid fields, so skip Rails' <div class="field_with_errors"> wrapper, which breaks
  # flex/grid layouts.
  ActionView::Base.field_error_proc = proc { |html_tag, _instance| html_tag }
end
