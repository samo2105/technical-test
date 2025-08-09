require 'spec_helper'
require 'yaml'
require 'stringio'
require_relative '../lib/questionnaire_validator'

RSpec.describe 'Form Builder Integration Tests' do
  let(:personal_info_config) { 'config/personal_information.yaml' }
  let(:situation_config) { 'config/about_the_situation.yaml' }
  let(:user_response_file) { 'config/user_response.yaml' }
  let(:user_response_alt_file) { 'spec/fixtures/user_response_alt.yaml' }

  describe 'Loading questionnaires from YAML files' do
    it 'loads personal information questionnaire correctly' do
      config = YAML.load_file(personal_info_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)

      expect(questionnaire.id).to eq('personal_information')
      expect(questionnaire.title).to eq('Personal Information')
      expect(questionnaire.questions.length).to eq(5)
      
      # Verify question types
      expect(questionnaire.questions[0]).to be_a(FormBuilder::TextQuestion)
      expect(questionnaire.questions[1]).to be_a(FormBuilder::BooleanQuestion)
      expect(questionnaire.questions[2]).to be_a(FormBuilder::TextQuestion)
      expect(questionnaire.questions[3]).to be_a(FormBuilder::RadioQuestion)
      expect(questionnaire.questions[4]).to be_a(FormBuilder::CheckboxQuestion)
    end

    it 'loads situation questionnaire correctly' do
      config = YAML.load_file(situation_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)

      expect(questionnaire.id).to eq('about_the_situation')
      expect(questionnaire.title).to eq('About the Situation')
      expect(questionnaire.questions.length).to eq(4)
      
      # Verify visibility conditions
      state_question = questionnaire.questions.find { |q| q.id == 'state' }
      expect(state_question.visibility_condition).to be_a(FormBuilder::AndCondition)
      
      country_question = questionnaire.questions.find { |q| q.id == 'country' }
      expect(country_question.visibility_condition).to be_a(FormBuilder::ValueCheckCondition)
    end
  end

  describe 'Testing different user response scenarios' do
    let(:personal_info_questionnaire) do
      config = YAML.load_file(personal_info_config)
      FormBuilder::Questionnaire.from_config(config)
    end

    let(:situation_questionnaire) do
      config = YAML.load_file(situation_config)
      FormBuilder::Questionnaire.from_config(config)
    end

    context 'with default user responses (have_alias: true, dv, live_in_us: true)' do
      let(:user_responses) { YAML.load_file(user_response_file) }

      it 'shows alias question because have_alias is true' do
        visible_questions = personal_info_questionnaire.visible_questions(user_responses)
        alias_question = visible_questions.find { |q| q.id == 'alias' }
        
        expect(alias_question).not_to be_nil
        expect(alias_question.text).to eq('What is your alias?')
      end

      it 'shows state question because both AND conditions are met' do
        visible_questions = situation_questionnaire.visible_questions(user_responses)
        state_question = visible_questions.find { |q| q.id == 'state' }
        
        expect(state_question).not_to be_nil
        expect(state_question.text).to eq('What state do you live in?')
      end

      it 'hides country question because live_in_us is true' do
        visible_questions = situation_questionnaire.visible_questions(user_responses)
        country_question = visible_questions.find { |q| q.id == 'country' }
        
        expect(country_question).to be_nil
      end
    end

    context 'with alternative user responses (have_alias: false, sa, live_in_us: false)' do
      let(:user_responses) { YAML.load_file(user_response_alt_file) }

      it 'hides alias question because have_alias is false' do
        visible_questions = personal_info_questionnaire.visible_questions(user_responses)
        alias_question = visible_questions.find { |q| q.id == 'alias' }
        
        expect(alias_question).to be_nil
      end

      it 'hides state question because situation is sa (not dv)' do
        visible_questions = situation_questionnaire.visible_questions(user_responses)
        state_question = visible_questions.find { |q| q.id == 'state' }
        
        expect(state_question).to be_nil
      end

      it 'shows country question because live_in_us is false' do
        visible_questions = situation_questionnaire.visible_questions(user_responses)
        country_question = visible_questions.find { |q| q.id == 'country' }
        
        expect(country_question).not_to be_nil
        expect(country_question.text).to eq('What country do you live in?')
      end
    end
  end

  describe 'Terminal output formatting' do
    let(:questionnaire) do
      config = YAML.load_file(personal_info_config)
      FormBuilder::Questionnaire.from_config(config)
    end

    context 'with user responses showing selected values' do
      let(:user_responses) do
        {
          'personal_information' => {
            'name' => 'Ubba Huang',
            'have_alias' => true,
            'alias' => 'Ub',
            'gender' => 'male',
            'ethnicity' => ['white', 'asian']
          }
        }
      end

      it 'formats output correctly with selected values marked' do
        output = capture_stdout { questionnaire.print(user_responses) }
        
        # Verify title
        expect(output).to include('**PERSONAL INFORMATION**')
        
        # Verify text question with constraints
        expect(output).to include('What is your name? (text question)')
        expect(output).to include('You can enter at least <10> characters and at most <100> characters.')
        
        # Verify boolean question with selected value
        expect(output).to include('Do you have an alias? (boolean question)')
        expect(output).to include('- (x) Yes (value: true)')
        expect(output).to include('- ( ) No (value: false)')
        
        # Verify conditional question visible
        expect(output).to include('What is your alias? (text question)')
        expect(output).to include('<Visible> have_alias: true')
        
        # Verify radio question with selected option
        expect(output).to include('What is your gender? (radio question)')
        expect(output).to include('- (x) Male (value: \'male\')')
        expect(output).to include('- ( ) Female (value: \'female\')')
        
        # Verify checkbox question with multiple selected options
        expect(output).to include('Select all that apply. (checkbox question)')
        expect(output).to include('- [x] White (value: \'white\')')
        expect(output).to include('- [x] Asian (value: \'asian\')')
        expect(output).to include('- [ ] Black (value: \'black\')')
        expect(output).to include('- [ ] Other (value: \'_\')')
      end
    end
  end

  describe 'Complex visibility conditions' do
    let(:situation_questionnaire) do
      config = YAML.load_file(situation_config)
      FormBuilder::Questionnaire.from_config(config)
    end

    it 'correctly evaluates AND conditions for state question' do
      # Case 1: Both conditions true
      user_responses = {
        'about_the_situation' => {
          'live_in_us' => true,
          'which_situation' => 'dv'
        }
      }
      
      visible_questions = situation_questionnaire.visible_questions(user_responses)
      state_question = visible_questions.find { |q| q.id == 'state' }
      expect(state_question).not_to be_nil

      # Case 2: One condition false
      user_responses['about_the_situation']['which_situation'] = 'sa'
      
      visible_questions = situation_questionnaire.visible_questions(user_responses)
      state_question = visible_questions.find { |q| q.id == 'state' }
      expect(state_question).to be_nil

      # Case 3: Other condition false
      user_responses['about_the_situation']['which_situation'] = 'dv'
      user_responses['about_the_situation']['live_in_us'] = false
      
      visible_questions = situation_questionnaire.visible_questions(user_responses)
      state_question = visible_questions.find { |q| q.id == 'state' }
      expect(state_question).to be_nil
    end

    it 'formats AND conditions correctly in output' do
      user_responses = {
        'about_the_situation' => {
          'live_in_us' => true,
          'which_situation' => 'dv'
        }
      }

      output = capture_stdout { situation_questionnaire.print(user_responses) }
      
      expect(output).to include('<AND Visible> live_in_us: true')
      expect(output).to include('<AND Visible> which_situation: \'dv\'')
    end
  end

  describe 'Preset options functionality' do
    it 'correctly applies ethnicity preset for checkbox questions' do
      config = YAML.load_file(personal_info_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)
      
      ethnicity_question = questionnaire.questions.find { |q| q.id == 'ethnicity' }
      expect(ethnicity_question).to be_a(FormBuilder::CheckboxQuestion)
      
      all_options = ethnicity_question.all_options
      labels = all_options.map { |opt| opt['label'] }
      
      expect(labels).to include('White', 'Black', 'Asian', 'Hispanic', 'Other', 'None of the above')
      expect(all_options.length).to eq(6) # 4 ethnicities + Other + None of the above
    end

    it 'correctly applies gender preset for radio questions' do
      config = YAML.load_file(personal_info_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)
      
      gender_question = questionnaire.questions.find { |q| q.id == 'gender' }
      expect(gender_question).to be_a(FormBuilder::RadioQuestion)
      
      labels = gender_question.options.map { |opt| opt['label'] }
      expect(labels).to include('Male', 'Female', 'X')
      expect(gender_question.options.length).to eq(3)
    end

    it 'correctly applies US states preset for dropdown questions' do
      config = YAML.load_file(situation_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)
      
      state_question = questionnaire.questions.find { |q| q.id == 'state' }
      expect(state_question).to be_a(FormBuilder::DropdownQuestion)
      
      labels = state_question.options.map { |opt| opt['label'] }
      expect(labels).to include('California', 'Florida', 'New York', 'Texas', 'Washington')
      expect(state_question.options.length).to eq(5)
    end

    it 'correctly applies countries preset for dropdown questions' do
      config = YAML.load_file(situation_config)
      questionnaire = FormBuilder::Questionnaire.from_config(config)
      
      country_question = questionnaire.questions.find { |q| q.id == 'country' }
      expect(country_question).to be_a(FormBuilder::DropdownQuestion)
      
      labels = country_question.options.map { |opt| opt['label'] }
      expect(labels).to include('Canada', 'Mexico', 'United States')
      expect(country_question.options.length).to eq(3)
    end
  end

  describe 'JSON Schema validation' do
    it 'validates correct YAML configurations' do
      config = YAML.load_file(personal_info_config)
      expect { FormBuilder::QuestionnaireValidator.validate(config) }.not_to raise_error
      
      config = YAML.load_file(situation_config)
      expect { FormBuilder::QuestionnaireValidator.validate(config) }.not_to raise_error
    end

    it 'rejects invalid configurations' do
      invalid_config = {
        'id' => 'test',
        'title' => 'Test',
        'questions' => [
          {
            'id' => 'invalid',
            'text' => 'Invalid question',
            'type' => 'unknown_type' # Invalid type
          }
        ]
      }

      expect {
        FormBuilder::QuestionnaireValidator.validate(invalid_config)
      }.to raise_error(FormBuilder::ValidationError)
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