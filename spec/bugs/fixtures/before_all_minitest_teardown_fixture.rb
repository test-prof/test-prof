# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../../../../../lib", __FILE__)
require "minitest/autorun"
require "active_support/core_ext/module/attribute_accessors"
require "test_prof/recipes/minitest/before_all"

TestProf::BeforeAll.adapter = TestProf::BeforeAll::NoopAdapter

class MultipleAfterAllHooksTest < Minitest::Test
  include TestProf::BeforeAll::Minitest

  before_all { @setups = [:first] }

  after_all { puts "first after_all ran" }

  before_all { @setups << :second }

  after_all { puts "second after_all ran" }

  def test_runs_both_before_all_hooks
    assert_equal %i[first second], @setups
  end
end
