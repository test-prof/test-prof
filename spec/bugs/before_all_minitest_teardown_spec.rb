# frozen_string_literal: true

describe "before_all + multiple after_all hooks", type: :integration do
  specify "runs every after_all hook" do
    output = run_minitest("before_all_minitest_teardown", chdir: File.join(__dir__, "fixtures"))

    expect(output).to include("first after_all ran", "second after_all ran")
  end
end
