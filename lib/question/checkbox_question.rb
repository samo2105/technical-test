require_relative 'question'
require_relative '../modules/print_utilities'

module FormBuilder
  class CheckboxQuestion < Question
    include PrintUtilities
    
    attr_accessor :options, :none_of_above, :other_option, :preset
    
    PRESET_ETHNICITIES = [
      { 'label' => 'White', 'value' => 'white' },
      { 'label' => 'Black', 'value' => 'black' },
      { 'label' => 'Asian', 'value' => 'asian' },
      { 'label' => 'Hispanic', 'value' => 'hispanic' }
    ].freeze

    def initialize(id:, text:, type: 'checkbox', options: [], none_of_above: false, other_option: false, preset: nil, visibility_condition: nil)
      super(id: id, text: text, type: type, visibility_condition: visibility_condition)
      @options = options
      @none_of_above = none_of_above
      @other_option = other_option
      @preset = preset
      apply_preset if @preset
    end

    def configure_from_hash(config)
      @options = config['options'] || []
      @none_of_above = config['none_of_above'] || false
      @other_option = config['other_option'] || false
      @preset = config['preset']
      apply_preset if @preset
    end

    def apply_preset
      case @preset
      when 'ethnicities'
        @options = PRESET_ETHNICITIES.dup
        @other_option = true
        @none_of_above = true
      end
    end

    def all_options
      options = @options.dup
      options << { 'label' => 'Other', 'value' => '_' } if @other_option
      options << { 'label' => 'None of the above', 'value' => 'none_of_the_above' } if @none_of_above
      options
    end

    def print(user_answer)
      all_options.each do |option|
        checked = user_answer.is_a?(Array) && user_answer.include?(option['value']) ? 'x' : ' '
        puts "  - [#{checked}] #{option['label']} (value: #{format_value(option['value'])})"
      end
    end
  end
end 