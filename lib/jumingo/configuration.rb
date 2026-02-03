# frozen_string_literal: true

module Jumingo
  class Configuration
    DEFAULT_BASE_URL = "https://api.jumingo.com"
    DEFAULT_TIMEOUT = 30
    DEFAULT_OPEN_TIMEOUT = 10
    DEFAULT_RETRIES = 0

    attr_accessor :base_url, :api_key, :timeout, :open_timeout, :retries, :logger

    def initialize
      @base_url = DEFAULT_BASE_URL
      @api_key = nil
      @timeout = DEFAULT_TIMEOUT
      @open_timeout = DEFAULT_OPEN_TIMEOUT
      @retries = DEFAULT_RETRIES
      @logger = nil
    end
  end
end
