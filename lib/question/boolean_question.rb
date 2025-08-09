require_relative 'question'

module FormBuilder
  class BooleanQuestion < Question
    
    def initialize(id:, text:, type: 'boolean', visibility_condition: nil)
      super(id: id, text: text, type: type, visibility_condition: visibility_condition)
    end

    def configure_from_hash(config)
      # No additional configuration for boolean questions
      return
    end

    def print(user_answer)
      yes_selected = user_answer == true ? 'x' : ' '
      no_selected = user_answer == false ? 'x' : ' '
      
      puts "  - (#{yes_selected}) Yes (value: true)"
      puts "  - (#{no_selected}) No (value: false)"
    end
  end
end 