# Jumingo

Ruby client for the Jumingo shipping API.

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add jumingo
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install jumingo
```

## Usage

```ruby
require "jumingo"

client = Jumingo::Client.new(
  Jumingo::Configuration.new.tap do |config|
    config.api_key = "your-api-key"
    config.base_url = "https://api.jumingo.com"
    config.timeout = 30
    config.open_timeout = 10
  end
)
```

### Example Calls

```ruby
client.list_orders(params: { page: 1, itemsPerPage: 20 })
client.create_shipment({ reference: "ORDER-123" })
client.upload_shipment_file("s_fbf8e2a57185478194fa264583b5b388", "commercial-invoice", "/path/to/invoice.pdf")
```

### Pagination Helper

```ruby
client.each_page("/orders", params: { itemsPerPage: 50 }) do |orders|
  puts orders.count
end
```

### Error Handling

```ruby
begin
  client.get_order("missing-id")
rescue Jumingo::Errors::NotFound => e
  puts e.status
  puts e.body
end
```

### OpenAPI Source

The OpenAPI definition used to implement this client is stored at `openapi/jumingo.yaml`.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/florian2/jumingo.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
