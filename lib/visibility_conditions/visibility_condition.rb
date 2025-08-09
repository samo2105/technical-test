require_relative '../modules/print_utilities'

module FormBuilder
  class VisibilityCondition
    include PrintUtilities

    def evaluate(user_responses)
      raise NotImplementedError, "Subclasses must implement the evaluate method"
    end

    def format_visibility_condition
      raise NotImplementedError, "Subclasses must implement the format_visibility_condition method"
    end

    def format_single_condition
      raise NotImplementedError, "Subclasses must implement the format_single_condition method"
    end
  end
end 