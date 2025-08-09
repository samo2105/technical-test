require_relative 'question'
require_relative 'text_question'
require_relative 'checkbox_question'
require_relative 'radio_question'
require_relative 'dropdown_question'
require_relative 'boolean_question'
require_relative '../visibility_conditions/visibility_condition_factory'

module FormBuilder
  class Question
    
    def self.from_config(config)
      question_class = case config['type']
      when 'text'
        TextQuestion
      when 'checkbox'
        CheckboxQuestion
      when 'radio'
        RadioQuestion
      when 'dropdown'
        DropdownQuestion
      when 'boolean'
        BooleanQuestion
      else
        raise FormBuilder::ValidationError, "Unknown question type: #{config['type']}"
      end

      question = question_class.new(
        id: config['id'],
        text: config['text'],
        type: config['type']
      )

      question.configure_from_hash(config)

      if config['visibility_condition']
        question.visibility_condition = VisibilityCondition.from_config(config['visibility_condition'])
      end

      question
    end
  end
end 