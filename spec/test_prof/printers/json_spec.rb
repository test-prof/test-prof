# frozen_string_literal: true

require "test_prof/printers/json"

describe TestProf::Printers::Json do
  let(:printer) do
    Class.new do
      include TestProf::Printers::Json

      def self.dump(data)
        new.dump(data)
      end

      def dump(data)
        dump_json("test_profiler", data, filename: "test-profiler.json")
      end
    end
  end

  before do
    allow(File).to receive(:write)
    allow(TestProf).to receive(:artifact_path).and_call_original
  end

  it "writes the envelope JSON to a deterministic artifact path" do
    printer.dump(total: 1.5)

    expect(TestProf).to have_received(:artifact_path).with("test-profiler.json", timestamps: false)

    outpath = TestProf.artifact_path("test-profiler.json", timestamps: false)
    expect(File).to have_received(:write).with(outpath, String).once
  end

  it "wraps the payload into the uniform envelope" do
    payload = nil
    allow(File).to receive(:write) { |_outpath, data| payload = data }

    printer.dump(total: 1.5, count: 2)

    expect(JSON.parse(payload)).to eq(
      "profiler" => "test_profiler",
      "schema_version" => 1,
      "test_prof_version" => TestProf::VERSION,
      "data" => {"total" => 1.5, "count" => 2}
    )
  end

  it "logs the standardized report line" do
    printer.dump(total: 1.5)

    expect(TestProf.config.output.string).to match(%r{\[TEST PROF INFO\] Report written: profiler=test_profiler path=.*test-profiler\.json})
  end
end
