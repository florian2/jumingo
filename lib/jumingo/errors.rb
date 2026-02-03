# frozen_string_literal: true

module Jumingo
  class Error < StandardError
    attr_reader :status, :body, :headers

    def initialize(message = nil, status: nil, body: nil, headers: nil)
      super(message)
      @status = status
      @body = body
      @headers = headers
    end
  end

  module Errors
    class BadRequest < Error; end
    class Unauthorized < Error; end
    class Forbidden < Error; end
    class NotFound < Error; end
    class Conflict < Error; end
    class UnprocessableEntity < Error; end
    class RateLimited < Error; end
    class ServerError < Error; end
  end
end
