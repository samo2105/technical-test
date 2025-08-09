#!/usr/bin/env ruby

require_relative 'lib/form_builder'
require_relative 'lib/questionnaire_validator'
require 'optparse'
require 'yaml'

class QuestionnaireCLI
  
  def initialize
    @config_files = []
    @responses_file = nil
  end

  def run
    parse_options

    if @config_files.empty?
      puts "Error: You must specify at least one configuration file with --config"
      exit 1
    end

    user_responses = load_user_responses
    questionnaires = load_questionnaires

    questionnaires.each do |questionnaire|
      questionnaire.print(user_responses)
      puts
    end
  end

  private

  def parse_options
    parser = OptionParser.new do |opts|
      opts.banner = "Usage: ruby questionnaire.rb [options]"

      opts.on("--config CONFIG_FILES", "Configuration files separated by commas") do |config|
        @config_files = config.split(',').map(&:strip)
      end

      opts.on("--responses RESPONSES_FILE", "User responses file") do |responses|
        @responses_file = responses
      end

      opts.on("-h", "--help", "Show this help") do
        puts opts
        exit
      end
    end

    parser.parse!
  end

  def load_user_responses
    return {} unless @responses_file

    begin
      YAML.load_file(@responses_file) || {}
    rescue => e
      puts "Error loading responses: #{e.message}"
      {}
    end
  end

  def load_questionnaires
    questionnaires = []

    @config_files.each do |config_file|
      begin
        config = YAML.load_file(config_file)
        
        # Validate configuration using JSON Schema
        FormBuilder::QuestionnaireValidator.validate(config)
        
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        questionnaires << questionnaire
      rescue => e
        puts "Error loading #{config_file}: #{e.message}"
        exit 1
      end
    end

    questionnaires
  end
end

# Execute only if this file is run directly
if __FILE__ == $0
  cli = QuestionnaireCLI.new
  cli.run
end 