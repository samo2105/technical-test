require_relative 'visibility_condition'

module FormBuilder
  class NotCondition < VisibilityCondition
    attr_accessor :condition

    def initialize(condition:)
      @condition = condition
    end

    def evaluate(user_responses)
      !@condition.evaluate(user_responses)
    end

    def format_visibility_condition
      "<NOT Visible> #{@condition.format_single_condition}"
    end

    def format_single_condition
      "NOT #{@condition.format_single_condition}"
    end
  end
end 