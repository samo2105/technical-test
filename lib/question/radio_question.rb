require_relative 'question'
require_relative '../modules/print_utilities'

module FormBuilder
  class RadioQuestion < Question
    include PrintUtilities
    
    attr_accessor :options, :preset

    PRESET_GENDERS = [
      { 'label' => 'Male', 'value' => 'male' },
      { 'label' => 'Female', 'value' => 'female' },
      { 'label' => 'X', 'value' => 'x' }
    ].freeze

    def initialize(id:, text:, type: 'radio', options: [], preset: nil, visibility_condition: nil)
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
      when 'genders'
        @options = PRESET_GENDERS.dup
      end
    end

    def print(user_answer)
      @options.each do |option|
        selected = user_answer == option['value'] ? 'x' : ' '
        puts "  - (#{selected}) #{option['label']} (value: #{format_value(option['value'])})"
      end
    end
  end
end 