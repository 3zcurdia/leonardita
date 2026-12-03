# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  skip "/test/"
  enable_coverage :branch
  minimum_coverage line: 100
end

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "leonardita"

require "minitest/autorun"
require "webmock/minitest"
require "vcr"

VCR.configure do |config|
  config.cassette_library_dir = File.expand_path("fixtures/vcr_cassettes", __dir__)
  config.hook_into :webmock
  config.default_cassette_options = { record: :once }
end

def fixture(name)
  File.read(File.expand_path("fixtures/html/#{name}", __dir__), encoding: "UTF-8")
end
