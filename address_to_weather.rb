require 'open-uri'
require 'json'
require 'cgi'

# If you experience an error relating to SSL,
#   uncomment the following two lines:

# require 'openssl'
# OpenSSL::SSL::VERIFY_PEER = OpenSSL::SSL::VERIFY_NONE

def main
  puts "Let's get the weather forecast for your address."

  puts "What is the address you would like to know the weather for?"
  the_address = gets.chomp
  if the_address.empty?
    puts "Error: Address cannot be empty."
    return
  end
  url_safe_address = CGI.escape(the_address)

  # Geocoding API
  url_of_geocoding_data = "https://maps.googleapis.com/maps/api/geocode/json?address=#{url_safe_address}"

  begin
    raw_geocoding_data = URI.open(url_of_geocoding_data).read
    parsed_geocoding_data = JSON.parse(raw_geocoding_data)
  rescue StandardError => e
    puts "Error: Unable to connect to the geocoding service. #{e.message}"
    return
  end

  if parsed_geocoding_data["results"].any?
    results = parsed_geocoding_data["results"]
    first_result = results[0]
    geometry = first_result["geometry"]
    location = geometry["location"]
    the_latitude = location["lat"]
    the_longitude = location["lng"]
  else
    puts "Error: Could not find coordinates for the address provided."
    return
  end

  # Weather API
  # Using a placeholder API key for Dark Sky
  url_of_weather_data = "https://api.darksky.net/forecast/YOUR_DARK_SKY_API_KEY/#{the_latitude},#{the_longitude}"

  begin
    raw_weather_data = URI.open(url_of_weather_data).read
    parsed_weather_data = JSON.parse(raw_weather_data)
  rescue StandardError => e
    puts "Error: Unable to connect to the weather service. #{e.message}"
    return
  end

  the_temperature = parsed_weather_data.dig("currently", "temperature")
  the_hour_outlook = parsed_weather_data.dig("hourly", "summary")
  the_day_outlook = parsed_weather_data.dig("daily", "summary")

  if the_temperature.nil?
    puts "Error: Could not retrieve temperature data."
    return
  end

  puts "The current temperature at #{the_address} is #{the_temperature} degrees."
  puts "The outlook for the next hour is: #{the_hour_outlook || 'No outlook available'}"
  puts "The outlook for the next day is: #{the_day_outlook || 'No outlook available'}"
end

if __FILE__ == $0
  main
end
