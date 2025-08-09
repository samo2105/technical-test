require_relative 'visibility_condition'
require_relative 'value_check_condition'
require_relative 'and_condition'
require_relative 'or_condition'
require_relative 'not_condition'

module FormBuilder
  class VisibilityCondition
    def self.from_config(config)
      case config['type']
      when 'value_check'
        ValueCheckCondition.new(
          question_id: config['question_id'],
          value: config['value']
        )
      when 'and'
        AndCondition.new(
          conditions: config['conditions'].map { |c| from_config(c) }
        )
      when 'or'
        OrCondition.new(
          conditions: config['conditions'].map { |c| from_config(c) }
        )
      when 'not'
        NotCondition.new(
          condition: from_config(config['condition'])
        )
      else
        raise FormBuilder::ValidationError, "Unknown visibility condition type: #{config['type']}"
      end
    end
  end
end 