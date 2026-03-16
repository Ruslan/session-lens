# frozen_string_literal: true

# --- Rails-style Polyfills & Helpers ---
class Object
  def presence
    return unless respond_to?(:empty?) ? !empty? : !nil?

    self
  end

  def present?
    respond_to?(:empty?) ? !empty? : !!self
  end

  def blank?
    !present?
  end
end

class String
  def humanize
    capitalize.gsub('_', ' ')
  end
end

module TimeHelpers
  def current
    Time.now
  end
end
Time.extend(TimeHelpers)

require 'cgi'

def h(text)
  CGI.escapeHTML(text.to_s)
end

def number_with_delimiter(number)
  number.to_s.gsub(/(\d)(?=(\d\d\d)+(?!\d))/, '\\1,')
end

def number_with_precision(number, precision: 2)
  format("%.#{precision}f", number)
end

def distance_of_time_in_words(seconds)
  return '0s' if seconds.to_f <= 0

  if seconds < 60
    "#{seconds.round}s"
  elsif seconds < 3600
    "#{(seconds / 60).to_i}m #{(seconds % 60).round}s"
  else
    "#{(seconds / 3600).to_i}h #{((seconds % 3600) / 60).to_i}m"
  end
end
