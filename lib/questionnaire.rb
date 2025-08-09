require_relative 'question/question_factory'
require_relative 'terminal_printer'

module FormBuilder
  class Questionnaire
    attr_accessor :id, :title, :questions

    def initialize(id:, title:)
      @id = id
      @title = title
      @questions = []
    end

    def self.from_config(config)
      questionnaire = new(id: config['id'], title: config['title'])
      
      config['questions'].each do |question_config|
        question = Question.from_config(question_config)
        questionnaire.add_question(question)
      end
      
      questionnaire
    end

    def add_question(question)
      @questions << question
    end

    def visible_questions(user_responses = {})
      @questions.select { |question| question.visible?(user_responses) }
    end

    def print(user_responses = {})
      printer = TerminalPrinter.new(self)
      printer.print(user_responses)
    end
  end
end 