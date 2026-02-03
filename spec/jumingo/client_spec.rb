# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jumingo::Client do
  let(:config) do
    Jumingo::Configuration.new.tap do |cfg|
      cfg.api_key = "test-token"
      cfg.base_url = "https://api.jumingo.com"
    end
  end

  let(:client) { described_class.new(config) }

  def json_headers
    { "Content-Type" => "application/json" }
  end

  describe "Carrier endpoints" do
    it "calls carrier access points search" do
      payload = { "postalCode" => "10115" }

      stub_request(:post, "https://api.jumingo.com/v1/carrier/access-points-search")
        .with(body: payload.to_json, headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: { "accessPoints" => [] }.to_json, headers: json_headers)

      response = client.carrier_access_points_search(payload)
      expect(response).to be_a(Jumingo::Models::Object)
      expect(response.accessPoints).to eq([])
    end

    it "raises on carrier access points search errors" do
      stub_request(:post, "https://api.jumingo.com/v1/carrier/access-points-search")
        .to_return(status: 401, body: { message: "Unauthorized" }.to_json, headers: json_headers)

      expect { client.carrier_access_points_search({}) }.to raise_error(Jumingo::Errors::Unauthorized)
    end
  end

  describe "Cart endpoints" do
    it "calculates cart total" do
      payload = { "items" => [] }

      stub_request(:post, "https://api.jumingo.com/v1/cart/total")
        .with(body: payload.to_json, headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: { "gross" => 12.5 }.to_json, headers: json_headers)

      response = client.cart_total(payload)
      expect(response.gross).to eq(12.5)
    end

    it "raises on cart total errors" do
      stub_request(:post, "https://api.jumingo.com/v1/cart/total")
        .to_return(status: 403, body: { message: "Forbidden" }.to_json, headers: json_headers)

      expect { client.cart_total({}) }.to raise_error(Jumingo::Errors::Forbidden)
    end
  end

  describe "Connection endpoints" do
    it "lists connections" do
      stub_request(:get, "https://api.jumingo.com/v1/connections")
        .with(headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: [{ "name" => "Connection A" }].to_json, headers: json_headers)

      response = client.list_connections
      expect(response).to be_a(Array)
      expect(response.first.name).to eq("Connection A")
    end

    it "raises on connection fetch errors" do
      stub_request(:get, "https://api.jumingo.com/v1/connections/uuid-1")
        .to_return(status: 404, body: { message: "Not found" }.to_json, headers: json_headers)

      expect { client.get_connection("uuid-1") }.to raise_error(Jumingo::Errors::NotFound)
    end
  end

  describe "Order endpoints" do
    it "lists orders" do
      stub_request(:get, "https://api.jumingo.com/v1/orders")
        .with(headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: [{ "orderNumber" => "ORD-1" }].to_json, headers: json_headers)

      response = client.list_orders
      expect(response.first.orderNumber).to eq("ORD-1")
    end

    it "raises on order errors" do
      stub_request(:get, "https://api.jumingo.com/v1/orders/123")
        .to_return(status: 401, body: { message: "Unauthorized" }.to_json, headers: json_headers)

      expect { client.get_order(123) }.to raise_error(Jumingo::Errors::Unauthorized)
    end
  end

  describe "Shipment endpoints" do
    it "lists shipments" do
      stub_request(:get, "https://api.jumingo.com/v1/shipments")
        .with(headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: [{ "status" => "draft" }].to_json, headers: json_headers)

      response = client.list_shipments
      expect(response.first.status).to eq("draft")
    end

    it "raises on shipment errors" do
      stub_request(:delete, "https://api.jumingo.com/v1/shipments/ship-1")
        .to_return(status: 422, body: { message: "Invalid" }.to_json, headers: json_headers)

      expect { client.delete_shipment("ship-1") }.to raise_error(Jumingo::Errors::UnprocessableEntity)
    end
  end

  describe "Shipment rate endpoints" do
    it "creates shipment rate" do
      payload = { "shipment" => "data" }

      stub_request(:post, "https://api.jumingo.com/v1/shipment-rates")
        .with(body: payload.to_json, headers: { "X-Auth-Token" => "test-token" })
        .to_return(status: 200, body: { "rate" => 9.99 }.to_json, headers: json_headers)

      response = client.create_shipment_rate(payload)
      expect(response.rate).to eq(9.99)
    end

    it "raises on shipment rate errors" do
      stub_request(:post, "https://api.jumingo.com/v1/shipment-rates")
        .to_return(status: 500, body: { message: "Server error" }.to_json, headers: json_headers)

      expect { client.create_shipment_rate({}) }.to raise_error(Jumingo::Errors::ServerError)
    end
  end
end
