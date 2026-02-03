# frozen_string_literal: true

module Jumingo
  module Models
    class Object
      def initialize(attributes = {})
        @attributes = attributes.transform_keys { |key| key.to_s }
      end

      def [](key)
        @attributes[key.to_s]
      end

      def to_h
        @attributes.dup
      end

      def respond_to_missing?(name, include_private = false)
        @attributes.key?(name.to_s) || super
      end

      def method_missing(name, *args, &block)
        return @attributes[name.to_s] if @attributes.key?(name.to_s)

        super
      end
    end

    def self.parse(value)
      case value
      when Array
        value.map { |item| parse(item) }
      when Hash
        Object.new(value.transform_values { |v| parse(v) })
      else
        value
      end
    end
  end
end
