# frozen_string_literal: true

require_relative "jumingo/version"
require_relative "jumingo/configuration"
require_relative "jumingo/errors"
require_relative "jumingo/models"
require_relative "jumingo/client"

module Jumingo
  def self.configure
    yield(configuration)
  end

  def self.configuration
    @configuration ||= Configuration.new
  end
end
