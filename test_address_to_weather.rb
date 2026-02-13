require 'minitest/autorun'
require 'minitest/mock'
require_relative 'address_to_weather'
require 'stringio'

class TestAddressToWeather < Minitest::Test
  def setup
    @mock_geo_response = {
      "results" => [
        {
          "geometry" => {
            "location" => {
              "lat" => 42.0564594,
              "lng" => -87.675267
            }
          }
        }
      ],
      "status" => "OK"
    }.to_json

    @mock_weather_response = {
      "currently" => { "temperature" => 55.4 },
      "hourly" => { "summary" => "Partly cloudy for the hour." },
      "daily" => { "summary" => "Mixed precipitation throughout the week." }
    }.to_json
  end

  def test_main_happy_path
    # Mock URI.open
    mock_open = Minitest::Mock.new
    mock_open.expect :read, @mock_geo_response
    mock_open.expect :read, @mock_weather_response

    URI.stub :open, mock_open do
      # Mock gets
      $stdin = StringIO.new("Evanston, IL\n")

      out, err = capture_io do
        main
      end

      assert_match /The current temperature at Evanston, IL is 55.4 degrees/, out
      assert_match /The outlook for the next hour is: Partly cloudy for the hour/, out
      assert_match /The outlook for the next day is: Mixed precipitation throughout the week/, out
    end

    mock_open.verify
  ensure
    $stdin = STDIN
  end

  def test_main_address_not_found
    mock_geo_empty = { "results" => [], "status" => "ZERO_RESULTS" }.to_json

    mock_open = Minitest::Mock.new
    mock_open.expect :read, mock_geo_empty

    URI.stub :open, mock_open do
      $stdin = StringIO.new("Invalid Address\n")

      out, err = capture_io do
        main
      end

      assert_match /Error: Could not find coordinates for the address provided/, out
    end

    mock_open.verify
  ensure
    $stdin = STDIN
  end

  def test_main_weather_missing_data
    mock_weather_incomplete = { "currently" => {} }.to_json

    mock_open = Minitest::Mock.new
    mock_open.expect :read, @mock_geo_response
    mock_open.expect :read, mock_weather_incomplete

    URI.stub :open, mock_open do
      $stdin = StringIO.new("Evanston, IL\n")

      out, err = capture_io do
        main
      end

      assert_match /Error: Could not retrieve temperature data/, out
    end

    mock_open.verify
  ensure
    $stdin = STDIN
  end

  def test_main_empty_input
    $stdin = StringIO.new("\n")

    out, err = capture_io do
      main
    end

    assert_match /Error: Address cannot be empty/, out
  ensure
    $stdin = STDIN
  end
end
