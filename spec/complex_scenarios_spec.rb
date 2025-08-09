require 'spec_helper'
require 'yaml'
require 'stringio'

RSpec.describe 'Complex Visibility Scenarios' do
  let(:complex_config_file) { 'spec/fixtures/test_complex_conditions.yaml' }
  let(:student_responses_file) { 'spec/fixtures/test_responses_student.yaml' }
  let(:professional_responses_file) { 'spec/fixtures/test_responses_professional.yaml' }

  describe 'Complex nested conditions' do
    let(:questionnaire) do
      config = YAML.load_file(complex_config_file)
      FormBuilder::Questionnaire.from_config(config)
    end

    context 'when user selects student category' do
      let(:user_responses) { YAML.load_file(student_responses_file) }

      it 'shows questions specific to students' do
        visible_questions = questionnaire.visible_questions(user_responses)
        visible_ids = visible_questions.map(&:id)

        # Questions that SHOULD be visible
        expect(visible_ids).to include('base_question')
        expect(visible_ids).to include('age')
        expect(visible_ids).to include('category')
        expect(visible_ids).to include('student_info') # AND: base_question=true AND category=student
        expect(visible_ids).to include('young_or_old')  # OR: category=student OR category=retired

        # Questions that should NOT be visible
        expect(visible_ids).not_to include('professional_info') # AND: category=professional
        expect(visible_ids).not_to include('not_student_benefits') # NOT student
      end

      it 'formats student-specific output correctly' do
        output = capture_stdout { questionnaire.print(user_responses) }

        expect(output).to include('**COMPLEX VISIBILITY CONDITIONS TEST**')
        expect(output).to include('What is your field of study? (text question)')
        expect(output).to include('- (x) Student (value: \'student\')')
        expect(output).to include('- [x] Under 25 (value: \'young\')')
        
        # Verify that professional questions don't appear
        expect(output).not_to include('What is your profession?')
        expect(output).not_to include('Do you receive any benefits?')
      end

      it 'shows correct visibility conditions in output' do
        output = capture_stdout { questionnaire.print(user_responses) }

        expect(output).to include('<Visible> base_question: true')
        expect(output).to include('<AND Visible> base_question: true')
        expect(output).to include('<AND Visible> category: \'student\'')
        expect(output).to include('<OR Visible>')
      end
    end

    context 'when user selects professional category' do
      let(:user_responses) { YAML.load_file(professional_responses_file) }

      it 'shows questions specific to professionals' do
        visible_questions = questionnaire.visible_questions(user_responses)
        visible_ids = visible_questions.map(&:id)

        # Questions that SHOULD be visible
        expect(visible_ids).to include('base_question')
        expect(visible_ids).to include('age')
        expect(visible_ids).to include('category')
        expect(visible_ids).to include('professional_info') # AND: base_question=true AND category=professional
        expect(visible_ids).to include('not_student_benefits') # AND: base_question=true AND NOT student

        # Questions that should NOT be visible
        expect(visible_ids).not_to include('student_info') # category=student
        expect(visible_ids).not_to include('young_or_old') # OR: neither student nor retired
      end

      it 'formats professional-specific output correctly' do
        output = capture_stdout { questionnaire.print(user_responses) }

        expect(output).to include('What is your profession? (text question)')
        expect(output).to include('Do you receive any benefits? (boolean question)')
        expect(output).to include('- (x) Professional (value: \'professional\')')
        expect(output).to include('- ( ) No (value: false)')
        
        # Verify that student questions don't appear
        expect(output).not_to include('What is your field of study?')
        expect(output).not_to include('Select your age group')
      end
    end

    context 'when base_question is false' do
      let(:user_responses) do
        {
          'complex_conditions_test' => {
            'base_question' => false
          }
        }
      end

      it 'hides all conditional questions' do
        visible_questions = questionnaire.visible_questions(user_responses)
        visible_ids = visible_questions.map(&:id)

        # Only the base question should be visible
        expect(visible_ids).to eq(['base_question'])
        
        # All others should be hidden
        expect(visible_ids).not_to include('age')
        expect(visible_ids).not_to include('category')
        expect(visible_ids).not_to include('student_info')
        expect(visible_ids).not_to include('professional_info')
        expect(visible_ids).not_to include('not_student_benefits')
        expect(visible_ids).not_to include('young_or_old')
      end
    end

    context 'when user selects retired category' do
      let(:user_responses) do
        {
          'complex_conditions_test' => {
            'base_question' => true,
            'age' => '70',
            'category' => 'retired',
            'young_or_old' => ['old'],
            'not_student_benefits' => true
          }
        }
      end

      it 'shows appropriate questions for retired users' do
        visible_questions = questionnaire.visible_questions(user_responses)
        visible_ids = visible_questions.map(&:id)

        expect(visible_ids).to include('base_question')
        expect(visible_ids).to include('age')
        expect(visible_ids).to include('category')
        expect(visible_ids).to include('not_student_benefits') # NOT student = true
        expect(visible_ids).to include('young_or_old') # OR: category=retired

        # Don't show student or professional specific questions
        expect(visible_ids).not_to include('student_info')
        expect(visible_ids).not_to include('professional_info')
      end
    end
  end

  describe 'Testing NOT conditions specifically' do
    let(:questionnaire) do
      config = YAML.load_file(complex_config_file)
      FormBuilder::Questionnaire.from_config(config)
    end

    it 'correctly evaluates NOT condition when inner condition is false' do
      user_responses = {
        'complex_conditions_test' => {
          'base_question' => true,
          'category' => 'professional' # NOT student = true
        }
      }

      not_student_question = questionnaire.questions.find { |q| q.id == 'not_student_benefits' }
      expect(not_student_question.visible?(user_responses)).to be true
    end

    it 'correctly evaluates NOT condition when inner condition is true' do
      user_responses = {
        'complex_conditions_test' => {
          'base_question' => true,
          'category' => 'student' # NOT student = false
        }
      }

      not_student_question = questionnaire.questions.find { |q| q.id == 'not_student_benefits' }
      expect(not_student_question.visible?(user_responses)).to be false
    end

    it 'formats NOT conditions correctly in output' do
      user_responses = {
        'complex_conditions_test' => {
          'base_question' => true,
          'category' => 'professional',
          'not_student_benefits' => true
        }
      }

      output = capture_stdout { questionnaire.print(user_responses) }
      
      expect(output).to include('<AND Visible> base_question: true')
      expect(output).to include('<AND Visible> NOT category: \'student\'')
    end
  end

  describe 'Testing OR conditions specifically' do
    let(:questionnaire) do
      config = YAML.load_file(complex_config_file)
      FormBuilder::Questionnaire.from_config(config)
    end

    it 'shows question when first OR condition is true' do
      user_responses = {
        'complex_conditions_test' => {
          'category' => 'student' # First condition true
        }
      }

      young_or_old_question = questionnaire.questions.find { |q| q.id == 'young_or_old' }
      expect(young_or_old_question.visible?(user_responses)).to be true
    end

    it 'shows question when second OR condition is true' do
      user_responses = {
        'complex_conditions_test' => {
          'category' => 'retired' # Second condition true
        }
      }

      young_or_old_question = questionnaire.questions.find { |q| q.id == 'young_or_old' }
      expect(young_or_old_question.visible?(user_responses)).to be true
    end

    it 'hides question when neither OR condition is true' do
      user_responses = {
        'complex_conditions_test' => {
          'category' => 'professional' # Neither student nor retired
        }
      }

      young_or_old_question = questionnaire.questions.find { |q| q.id == 'young_or_old' }
      expect(young_or_old_question.visible?(user_responses)).to be false
    end
  end

  describe 'Mixed configuration files testing' do
    it 'works correctly with multiple different questionnaires' do
      # Load multiple questionnaires with different complexities
      personal_config = YAML.load_file('config/personal_information.yaml')
      complex_config = YAML.load_file(complex_config_file)
      
      personal_questionnaire = FormBuilder::Questionnaire.from_config(personal_config)
      complex_questionnaire = FormBuilder::Questionnaire.from_config(complex_config)

      # Responses that affect both questionnaires
      user_responses = {
        'personal_information' => {
          'have_alias' => true,
          'gender' => 'female'
        },
        'complex_conditions_test' => {
          'base_question' => true,
          'category' => 'student'
        }
      }

      # Verify that conditions are evaluated correctly in each questionnaire
      personal_visible = personal_questionnaire.visible_questions(user_responses)
      complex_visible = complex_questionnaire.visible_questions(user_responses)

      # Personal questionnaire: alias should be visible
      expect(personal_visible.map(&:id)).to include('alias')
      
      # Complex questionnaire: student questions should be visible
      expect(complex_visible.map(&:id)).to include('student_info')
      expect(complex_visible.map(&:id)).not_to include('professional_info')
    end
  end

  private

  def capture_stdout
    old_stdout = $stdout
    $stdout = StringIO.new
    yield
    $stdout.string
  ensure
    $stdout = old_stdout
  end
end 