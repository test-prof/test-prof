# frozen_string_literal: true

describe "EventProf callback.run without ActiveSupport" do
  def run_ruby(code)
    Bundler.with_unbundled_env do
      Open3.capture3(RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), "-e", code)
    end
  end

  it "does not log anything when test-prof is required" do
    stdout, stderr, status = run_ruby('require "test-prof"')

    expect(status).to be_success, stderr
    expect(stdout).to be_empty
  end

  it "logs an error when callback.run is activated" do
    stdout, stderr, status = run_ruby(
      'require "test-prof"; TestProf::EventProf::CustomEvents.activate_all("callback.run")'
    )

    expect(status).to be_success, stderr
    expect(stdout).to include('Failed to activate "callback.run" profiler')
  end
end
