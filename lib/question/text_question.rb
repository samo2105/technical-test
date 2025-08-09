require_relative 'question'

module FormBuilder
  class TextQuestion < Question
    attr_accessor :min_length, :max_length

    def initialize(id:, text:, type: 'text', min_length: nil, max_length: nil, visibility_condition: nil)
      super(id: id, text: text, type: type, visibility_condition: visibility_condition)
      @min_length = min_length
      @max_length = max_length
    end

    def configure_from_hash(config)
      @min_length = config['min_length']
      @max_length = config['max_length']
    end

    def print(user_answer)
      details = []
      if @min_length
        details << "at least <#{@min_length}> characters"
      end
      if @max_length
        details << "at most <#{@max_length}> characters"
      end
      
      if details.any?
        puts "   You can enter #{details.join(' and ')}."
      end
    end
  end
end 