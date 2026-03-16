#!/usr/bin/env ruby
# frozen_string_literal: true

require 'erb'
require 'json'
require 'time'
require 'optparse'

# Load SessionLens library
require_relative 'lib/session_lens/helpers'
require_relative 'lib/session_lens/models'
require_relative 'lib/session_lens/providers/opencode_provider'
require_relative 'lib/session_lens/providers/gemini_provider'

# --- CLI & Orchestration ---

options = {
  input: 'session.json',
  output: 'report.html',
  template: 'template.html.erb',
  provider: nil
}

OptionParser.new do |opts|
  opts.banner = 'Usage: ruby convert.rb [options]'
  opts.on('-i', '--input FILE', 'Input log file (default: session.json)') { |v| options[:input] = v }
  opts.on('-o', '--output FILE', 'Output HTML file (default: report.html)') { |v| options[:output] = v }
  opts.on('-p', '--provider NAME', 'Log provider: opencode, gemini (default: auto-detect)') do |v|
    options[:provider] = v
  end
  opts.on('-t', '--template FILE', 'ERB template file (default: template.html.erb)') { |v| options[:template] = v }
  opts.on('-h', '--help', 'Prints this help') do
    puts opts
    exit
  end
end.parse!

PROVIDERS = {
  'opencode' => OpenCodeProvider,
  'gemini'   => GeminiProvider
}.freeze

if __FILE__ == $PROGRAM_NAME
  unless File.exist?(options[:input])
    puts "Error: Input file '#{options[:input]}' not found."
    exit 1
  end

  unless File.exist?(options[:template])
    puts "Error: Template file '#{options[:template]}' not found."
    exit 1
  end

  begin
    json = JSON.parse(File.read(options[:input]))

    # Provider auto-detection
    if options[:provider].nil?
      detected_key = PROVIDERS.find { |_k, p| p.respond_to?(:detect) && p.detect(json) }&.first
      if detected_key
        puts "Auto-detected provider: #{detected_key}"
        options[:provider] = detected_key
      else
        puts "Error: Could not auto-detect provider. Please specify with --provider [#{PROVIDERS.keys.join(', ')}]"
        exit 1
      end
    end

    provider = PROVIDERS[options[:provider]]


    unless provider
      puts "Error: Unknown provider '#{options[:provider]}'. Available: #{PROVIDERS.keys.join(', ')}"
      exit 1
    end

    # Parse and generate models
    execution = provider.parse(json)

    # Required for ERB binding compatibility with the template
    messages = execution.loop.messages
    l = execution.loop

    # Render template
    template_content = File.read(options[:template])
    erb = ERB.new(template_content)
    html = erb.result(binding)

    File.write(options[:output], html)
    puts "Successfully generated report using '#{options[:provider]}' provider: #{options[:output]}"
  rescue JSON::ParserError => e
    puts "Error parsing JSON: #{e.message}"
    exit 1
  rescue StandardError => e
    puts "An error occurred: #{e.message}"
    puts e.backtrace.first(5).join("\n")
    exit 1
  end
end
