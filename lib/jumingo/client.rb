# frozen_string_literal: true

require "faraday"
require "faraday/multipart"
require "json"

module Jumingo
  class Client
    BASE_PATH = "/v1"

    def initialize(configuration = Jumingo.configuration)
      @configuration = configuration
    end

    def carrier_access_points_search(payload)
      request_json(:post, "#{BASE_PATH}/carrier/access-points-search", body: payload)
    end

    def cart_total(payload)
      request_json(:post, "#{BASE_PATH}/cart/total", body: payload)
    end

    def list_connections(params: {})
      request_json(:get, "#{BASE_PATH}/connections", params: params)
    end

    def get_connection(uuid)
      request_json(:get, "#{BASE_PATH}/connections/#{uuid}")
    end

    def create_connection(payload)
      request_json(:post, "#{BASE_PATH}/connections", body: payload)
    end

    def list_orders(params: {})
      request_json(:get, "#{BASE_PATH}/orders", params: params)
    end

    def get_order(id)
      request_json(:get, "#{BASE_PATH}/orders/#{id}")
    end

    def get_order_documents(id)
      request_json(:get, "#{BASE_PATH}/orders/#{id}/documents")
    end

    def create_order(payload)
      request_json(:post, "#{BASE_PATH}/orders", body: payload)
    end

    def list_shipments(params: {})
      request_json(:get, "#{BASE_PATH}/shipments", params: params)
    end

    def get_shipment(shipment_id)
      request_json(:get, "#{BASE_PATH}/shipments/#{shipment_id}")
    end

    def create_shipment(payload)
      request_json(:post, "#{BASE_PATH}/shipments", body: payload)
    end

    def update_shipment(shipment_id, payload)
      request_json(:put, "#{BASE_PATH}/shipments/#{shipment_id}", body: payload)
    end

    def patch_shipment(shipment_id, payload)
      request_json(:patch, "#{BASE_PATH}/shipments/#{shipment_id}", body: payload)
    end

    def delete_shipment(shipment_id)
      request_json(:delete, "#{BASE_PATH}/shipments/#{shipment_id}")
    end

    def cheapest_shipment_rate(payload, params: {})
      request_json(:post, "#{BASE_PATH}/shipments/cheapest", params: params, body: payload)
    end

    def create_shipment_rate(payload)
      request_json(:post, "#{BASE_PATH}/shipment-rates", body: payload)
    end

    def upload_shipment_file(uuid, type, file)
      file_part = file_part_for(file)
      request_multipart(:post, "#{BASE_PATH}/shipments/#{uuid}/file/upload/#{type}", body: { file: file_part })
    end

    def delete_shipment_file(uuid, type)
      request_json(:delete, "#{BASE_PATH}/shipments/#{uuid}/file/upload/#{type}")
    end

    def each_page(path, params: {}, items_per_page: 50)
      return enum_for(:each_page, path, params: params, items_per_page: items_per_page) unless block_given?

      page = 1
      loop do
        response = request_json(:get, path, params: params.merge(page: page, itemsPerPage: items_per_page))
        yield response
        break unless response.is_a?(Array)
        break if response.length < items_per_page

        page += 1
      end
    end

    private

    def request_json(method, path, params: nil, body: nil)
      response = connection.public_send(method) do |req|
        apply_headers(req)
        req.url(path)
        req.params.update(params) if params
        req.body = body if body
      end
      handle_response(response)
    end

    def request_multipart(method, path, body:)
      response = connection(multipart: true).public_send(method) do |req|
        apply_headers(req)
        req.url(path)
        req.body = body
      end
      handle_response(response)
    end

    def apply_headers(request)
      request.headers["X-AUTH-TOKEN"] = @configuration.api_key if @configuration.api_key
      request.headers["Accept"] = "application/json"
    end

    def connection(multipart: false)
      builder = Faraday.new(url: @configuration.base_url) do |f|
        f.request :multipart if multipart
        f.request :json
        f.response :json, content_type: /\bjson$/
        f.adapter Faraday.default_adapter
      end
      builder.options.timeout = @configuration.timeout
      builder.options.open_timeout = @configuration.open_timeout
      builder
    end

    def file_part_for(file)
      return file if file.is_a?(Faraday::Multipart::FilePart)
      return Faraday::Multipart::FilePart.new(file, "application/octet-stream") if file.is_a?(String)

      raise ArgumentError, "file must be a path or Faraday::Multipart::FilePart"
    end

    def handle_response(response)
      status = response.status
      body = response.body
      headers = response.headers

      return Models.parse(body) if status.between?(200, 299)

      error_class = case status
                    when 400 then Errors::BadRequest
                    when 401 then Errors::Unauthorized
                    when 403 then Errors::Forbidden
                    when 404 then Errors::NotFound
                    when 409 then Errors::Conflict
                    when 422 then Errors::UnprocessableEntity
                    when 429 then Errors::RateLimited
                    when 500..599 then Errors::ServerError
                    else Error
                    end

      message = body.is_a?(Hash) ? body["message"] || body["error"] : body.to_s
      raise error_class.new(message, status: status, body: body, headers: headers)
    end
  end
end
