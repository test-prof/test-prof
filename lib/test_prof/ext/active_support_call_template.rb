# frozen_string_literal: true

module TestProf
  module Ext
    module ActiveSupportCallTemplate
      module BuildOverride
        def build(filter, callback)
          template = super
          return template unless filter.equal?(callback.instance_variable_get(:@filter))

          kind, name = callback.kind, callback.name
          original = template.method(:make_lambda)
          template.define_singleton_method(:make_lambda) do
            TestProf::Filters::CallbackInvocation.new(original.call, kind, name, filter)
          end
          template
        end
      end
    end
  end
end

module TestProf
  module Filters
    class CallbackInvocation
      attr_reader :original, :kind, :name, :filter

      def initialize(original, kind, name, filter)
        @original = original
        @kind = kind
        @name = name
        @filter = filter
      end

      def call(target, value, &block)
        @original.call(target, value, &block)
      end

      def to_proc
        proc { |*args, &block| call(*args, &block) }
      end

      GEM_PATH = %r{\A.*/gems/(?<gem>[^/]+?)(?:-[0-9a-f]{12}|-\d[^/]*)?/(?<rest>.+)\z}

      def self.short_path(path)
        root = "#{Dir.pwd}/"
        return path.delete_prefix(root) if path.start_with?(root)

        match = GEM_PATH.match(path)
        match ? "#{match[:gem]}/#{match[:rest]}" : path
      end

      def filter_label
        @filter_label ||= build_filter_label
      end

      private

      def build_filter_label
        case filter
        when Symbol, String
          filter.to_s
        when Proc
          file, line = filter.source_location
          file ? "proc at #{self.class.short_path(file)}:#{line}" : "proc"
        when Module
          filter.name || filter.inspect
        else
          klass = filter.class.name || filter.class.inspect
          if filter.respond_to?(:attributes) && filter.attributes.is_a?(Array)
            "#{klass}(#{filter.attributes.join(", ")})"
          else
            klass
          end
        end
      end
    end
  end
end

if defined?(::ActiveSupport::Callbacks::CallTemplate)
  ActiveSupport::Callbacks::CallTemplate.singleton_class.prepend(
    TestProf::Ext::ActiveSupportCallTemplate::BuildOverride
  )
else
  TestProf.log(
    :error,
    <<~MSG
      Failed to activate "callback.run" profiler: ActiveSupport::Callbacks::CallTemplate is not defined.

      Make sure `active_support/callbacks` is loaded and you're using Rails >= 5.1
      (earlier versions have different callbacks internals and are not supported).
    MSG
  )
end
