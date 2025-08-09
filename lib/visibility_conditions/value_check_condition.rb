require_relative 'visibility_condition'

module FormBuilder
  class ValueCheckCondition < VisibilityCondition
    attr_accessor :question_id, :value

    def initialize(question_id:, value:)
      @question_id = question_id
      @value = value
    end

    def evaluate(user_responses)
      # Search across all user responses through all questionnaires
      user_responses.each do |questionnaire_id, responses|
        return responses[@question_id] == @value if responses.key?(@question_id)
      end
      false
    end

    def format_visibility_condition
      "<Visible> #{@question_id}: #{format_value(@value)}"
    end

    def format_single_condition
      "#{@question_id}: #{format_value(@value)}"
    end
  end
end 