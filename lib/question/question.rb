require_relative '../visibility_conditions/visibility_condition_factory'

module FormBuilder
  class Question
    attr_accessor :id, :text, :type, :visibility_condition

    def initialize(id:, text:, type:, visibility_condition: nil)
      @id = id
      @text = text
      @type = type
      @visibility_condition = visibility_condition
    end

    def visible?(user_responses)
      return true unless @visibility_condition

      @visibility_condition.evaluate(user_responses)
    end

    def configure_from_hash(config)
      raise NotImplementedError, "Subclasses must implement the configure_from_hash method"
    end
  end
end 