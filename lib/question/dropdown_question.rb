require_relative 'question'
require_relative '../modules/print_utilities'

module FormBuilder
  class DropdownQuestion < Question
    include PrintUtilities
    
    attr_accessor :options, :preset

    PRESET_US_STATES = [
      { 'label' => 'California', 'value' => 'ca' },
      { 'label' => 'Florida', 'value' => 'fl' },
      { 'label' => 'New York', 'value' => 'ny' },
      { 'label' => 'Texas', 'value' => 'tx' },
      { 'label' => 'Washington', 'value' => 'wa' }
    ].freeze

    PRESET_COUNTRIES = [
      { 'label' => 'Canada', 'value' => 'ca' },
      { 'label' => 'Mexico', 'value' => 'mx' },
      { 'label' => 'United States', 'value' => 'us' }
    ].freeze

    def initialize(id:, text:, type: 'dropdown', options: [], preset: nil, visibility_condition: nil)
      super(id: id, text: text, type: type, visibility_condition: visibility_condition)
      @options = options
      @preset = preset
      apply_preset if @preset
    end

    def configure_from_hash(config)
      @options = config['options'] || []
      @preset = config['preset']
      apply_preset if @preset
    end

    def apply_preset
      case @preset
      when 'us_states'
        @options = PRESET_US_STATES.dup
      when 'countries'
        @options = PRESET_COUNTRIES.dup
      end
    end

    def print(user_answer)
      @options.each do |option|
        selected = user_answer == option['value'] ? 'x' : ' '
        puts "  - <#{selected}> #{option['label']} (value: #{format_value(option['value'])})"
      end
    end
  end
end 