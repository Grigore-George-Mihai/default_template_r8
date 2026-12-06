# frozen_string_literal: true

require "rails_helper"

RSpec.describe SilentJobMiddleware do
  let(:middleware) { described_class.new }

  before { allow(JobNotifier).to receive(:silence).and_yield }

  it "runs a job enqueued with silent: true inside JobNotifier.silence" do
    expect { |job| middleware.call(nil, { "silent" => true }, "default", &job) }.to yield_control

    expect(JobNotifier).to have_received(:silence)
  end

  it "runs any other job as is" do
    expect { |job| middleware.call(nil, {}, "default", &job) }.to yield_control

    expect(JobNotifier).not_to have_received(:silence)
  end
end
