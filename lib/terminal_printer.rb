require_relative 'modules/print_utilities'

module FormBuilder
  class TerminalPrinter
    include PrintUtilities
    
    def initialize(questionnaire)
      @questionnaire = questionnaire
    end

    def print(user_responses = {})
      puts "**#{@questionnaire.title.upcase}**"
      puts

      visible_questions = @questionnaire.visible_questions(user_responses)
      
      visible_questions.each_with_index do |question, index|
        print_question(question, index + 1, user_responses)
        puts
      end
    end

    private

    def print_question(question, number, user_responses)
      puts "#{number}. #{question.text} (#{question.type} question)"
      
      user_answer = get_user_answer(question.id, user_responses)
      
      question.print(user_answer)

      if question.visibility_condition
        puts "   #{question.visibility_condition.format_visibility_condition}"
      end
    end

    def get_user_answer(question_id, user_responses)
      user_responses.each do |questionnaire_id, responses|
        return responses[question_id] if responses.key?(question_id)
      end
      nil
    end
  end
end 