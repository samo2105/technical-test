require_relative 'visibility_condition'

module FormBuilder
  class AndCondition < VisibilityCondition
    attr_accessor :conditions

    def initialize(conditions:)
      @conditions = conditions
    end

    def evaluate(user_responses)
      @conditions.all? { |condition| condition.evaluate(user_responses) }
    end

    def format_visibility_condition
      conditions_text = @conditions.map { |c| c.format_single_condition }.join("\n   <AND Visible> ")
      "<AND Visible> #{conditions_text}"
    end

    def format_single_condition
      @conditions.map { |c| c.format_single_condition }.join(' AND ')
    end
  end
end 