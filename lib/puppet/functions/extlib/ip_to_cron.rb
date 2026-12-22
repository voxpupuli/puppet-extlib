# frozen_string_literal: true

# Provides a "random" value to cron based on the machine IP address.
# used to avoid starting a certain cron job at the same time on all servers.
# Takes the runinterval in seconds and optionally the method used to derive the
# value from the IP address, and returns an array of [hour, minute].
#
# The method `last_octet` (default) uses the last octet of the IP address, `crc32`
# uses the crc32 checksum of the whole IP address, which distributes better when
# the IP allocation follows a pattern.
#
# The `crc32` method needs the Ruby `zlib` library (Ruby standard library, optional
# dependency). It is only loaded when `crc32` is used.
#
# example usage
# ```
# ip_to_cron(3600) - returns [ '*', one value between 0..59 ]
# ip_to_cron(1800) - returns [ '*', an array of two values between 0..59 ]
# ip_to_cron(7200) - returns [ an array of twelve values between 0..23, one value between 0..59 ]
# ip_to_cron(3600, 'crc32') - returns [ '*', one value between 0..59 ], derived from the crc32 of the IP
# ```
Puppet::Functions.create_function(:'extlib::ip_to_cron') do
  # @param runinterval The number of seconds to use as the run interval
  # @param method How to derive the value from the IP address: `last_octet` (default) or `crc32`
  # return [Array] Returns an array of the form `[hour, minute]`
  dispatch :ip_to_cron do
    optional_param 'Integer[1]', :runinterval
    optional_param "Enum['last_octet', 'crc32']", :method
    return_type 'Array'
  end

  def ip_to_cron(runinterval = 1800, method = 'last_octet')
    facts = closure_scope['facts']
    ip = facts['networking']['ip']
    seed = case method
           when 'crc32'
             require 'zlib'
             Zlib.crc32(ip.to_s)
           else ip.to_s.split('.')[3].to_i
           end

    if runinterval <= 3600
      occurances = 3600 / runinterval
      scope = 60
      base = seed % scope
      hour = '*'
      minute = (1..occurances).map { |i| (base - (scope / occurances * i)) % scope }.sort
    else
      occurances = 86_400 / runinterval
      scope = 24
      base = seed % scope
      hour = (1..occurances).map { |i| (base - (scope / occurances * i)) % scope }.sort
      minute = seed % 60
    end
    [hour, minute]
  end
end
