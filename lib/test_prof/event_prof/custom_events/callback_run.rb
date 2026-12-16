# frozen_string_literal: true

TestProf::EventProf::CustomEvents.register("callback.run") do
  require "test_prof/ext/active_support_call_template"

  TestProf::EventProf.monitor(
    TestProf::Filters::CallbackInvocation,
    "callback.run",
    :call,
    payload: ->(target, _value) { {label: "#{kind}_#{name} #{filter_label} (#{target.class})"} }
  )
end
