require 'spec_helper'
require 'yaml'
require 'stringio'

# Load CLI class
require_relative '../questionnaire'

RSpec.describe 'Output Verification Tests' do
  describe 'Testing specific file combinations and their outputs' do
    
    context 'Personal Information with user responses' do
      it 'produces expected output format' do
        config = YAML.load_file('config/personal_information.yaml')
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        
        user_responses = YAML.load_file('config/user_response.yaml')
        
        output = capture_stdout { questionnaire.print(user_responses) }
        
        expected_patterns = [
          '**PERSONAL INFORMATION**',
          '1. What is your name? (text question)',
          'You can enter at least <10> characters and at most <100> characters.',
          '2. Do you have an alias? (boolean question)',
          '- (x) Yes (value: true)',
          '- ( ) No (value: false)',
          '3. What is your alias? (text question)',
          'You can enter at most <200> characters.',
          '<Visible> have_alias: true',
          '4. What is your gender? (radio question)',
          '- (x) Male (value: \'male\')',
          '- ( ) Female (value: \'female\')',
          '- ( ) X (value: \'x\')',
          '5. Select all that apply. (checkbox question)',
          '- [ ] White (value: \'white\')',
          '- [ ] Black (value: \'black\')',
          '- [x] Asian (value: \'asian\')',
          '- [ ] Hispanic (value: \'hispanic\')',
          '- [ ] Other (value: \'_\')',
          '- [ ] None of the above (value: \'none_of_the_above\')'
        ]
        
        expected_patterns.each do |pattern|
          expect(output).to include(pattern), "Expected output to include: #{pattern}"
        end
      end
    end

    context 'Situation with user responses' do
      it 'produces expected output format with complex conditions' do
        config = YAML.load_file('config/about_the_situation.yaml')
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        
        user_responses = YAML.load_file('config/user_response.yaml')
        
        output = capture_stdout { questionnaire.print(user_responses) }
        
        expected_patterns = [
          '**ABOUT THE SITUATION**',
          '1. Which situation best applies to you? (radio question)',
          '- (x) Domestic Violence (value: \'dv\')',
          '- ( ) Sexual Assault (value: \'sa\')',
          '2. Do you live in the US? (boolean question)',
          '- (x) Yes (value: true)',
          '- ( ) No (value: false)',
          '3. What state do you live in? (dropdown question)',
          '- <x> California (value: \'ca\')',
          '- < > Florida (value: \'fl\')',
          '- < > New York (value: \'ny\')',
          '- < > Texas (value: \'tx\')',
          '- < > Washington (value: \'wa\')',
          '<AND Visible> live_in_us: true',
          '<AND Visible> which_situation: \'dv\''
        ]
        
        expected_patterns.each do |pattern|
          expect(output).to include(pattern), "Expected output to include: #{pattern}"
        end
        
        # Verify that country question does NOT appear
        expect(output).not_to include('What country do you live in?')
      end
    end

    context 'Alternative responses showing different visibility' do
      it 'shows different questions based on responses' do
        personal_config = YAML.load_file('config/personal_information.yaml')
        situation_config = YAML.load_file('config/about_the_situation.yaml')
        
        personal_questionnaire = FormBuilder::Questionnaire.from_config(personal_config)
        situation_questionnaire = FormBuilder::Questionnaire.from_config(situation_config)
        
        user_responses = YAML.load_file('spec/fixtures/user_response_alt.yaml')
        
        personal_output = capture_stdout { personal_questionnaire.print(user_responses) }
        situation_output = capture_stdout { situation_questionnaire.print(user_responses) }
        
        # Personal: alias should NOT appear (have_alias: false)
        expect(personal_output).not_to include('What is your alias?')
        
        # Situation: country SHOULD appear (live_in_us: false)
        expect(situation_output).to include('What country do you live in?')
        expect(situation_output).to include('- < > Canada (value: \'ca\')')
        expect(situation_output).to include('- < > Mexico (value: \'mx\')')
        expect(situation_output).to include('- < > United States (value: \'us\')')
        
        # Situation: state should NOT appear (which_situation: sa)
        expect(situation_output).not_to include('What state do you live in?')
      end
    end

    context 'Complex conditions testing' do
      it 'handles nested AND, OR, and NOT conditions correctly' do
        config = YAML.load_file('spec/fixtures/test_complex_conditions.yaml')
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        
        # Scenario 1: Student
        student_responses = YAML.load_file('spec/fixtures/test_responses_student.yaml')
        student_output = capture_stdout { questionnaire.print(student_responses) }
        
        expect(student_output).to include('**COMPLEX VISIBILITY CONDITIONS TEST**')
        expect(student_output).to include('What is your field of study?') # Student-specific
        expect(student_output).to include('- (x) Student (value: \'student\')')
        expect(student_output).to include('- [x] Under 25 (value: \'young\')')
        expect(student_output).not_to include('What is your profession?') # Professional-specific
        expect(student_output).not_to include('Do you receive any benefits?') # NOT student
        
        # Scenario 2: Professional  
        professional_responses = YAML.load_file('spec/fixtures/test_responses_professional.yaml')
        professional_output = capture_stdout { questionnaire.print(professional_responses) }
        
        expect(professional_output).to include('What is your profession?') # Professional-specific
        expect(professional_output).to include('Do you receive any benefits?') # NOT student = true
        expect(professional_output).to include('- (x) Professional (value: \'professional\')')
        expect(professional_output).to include('- ( ) No (value: false)')
        expect(professional_output).not_to include('What is your field of study?') # Student-specific
        expect(professional_output).not_to include('Select your age group') # OR: neither student nor retired
      end
    end

    context 'Multiple questionnaires together' do
      it 'combines multiple questionnaires correctly' do
        personal_config = YAML.load_file('config/personal_information.yaml')
        situation_config = YAML.load_file('config/about_the_situation.yaml')
        
        personal_questionnaire = FormBuilder::Questionnaire.from_config(personal_config)
        situation_questionnaire = FormBuilder::Questionnaire.from_config(situation_config)
        
        user_responses = YAML.load_file('config/user_response.yaml')
        
        combined_output = capture_stdout do
          personal_questionnaire.print(user_responses)
          puts # Empty line between questionnaires
          situation_questionnaire.print(user_responses)
        end
        
        # Verify that both titles appear
        expect(combined_output).to include('**PERSONAL INFORMATION**')
        expect(combined_output).to include('**ABOUT THE SITUATION**')
        
        # Verify order
        personal_pos = combined_output.index('**PERSONAL INFORMATION**')
        situation_pos = combined_output.index('**ABOUT THE SITUATION**')
        expect(personal_pos).to be < situation_pos
        
        # Verify specific content from each
        expect(combined_output).to include('What is your alias?') # Visible in personal
        expect(combined_output).to include('What state do you live in?') # Visible in situation
        expect(combined_output).not_to include('What country do you live in?') # Not visible
      end
    end

    context 'Empty responses handling' do
      it 'handles missing responses gracefully' do
        config = YAML.load_file('config/personal_information.yaml')
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        
        # No user responses
        empty_responses = {}
        
        output = capture_stdout { questionnaire.print(empty_responses) }
        
        expect(output).to include('**PERSONAL INFORMATION**')
        expect(output).to include('What is your name?')
        expect(output).to include('Do you have an alias?')
        
        # Verify no values are selected
        expect(output).to include('- ( ) Yes (value: true)')
        expect(output).to include('- ( ) No (value: false)')
        expect(output).not_to include('- (x)')
        expect(output).not_to include('- [x]')
        
        # The conditional question (alias) should NOT appear
        expect(output).not_to include('What is your alias?')
      end
    end

    context 'Preset options verification' do
      it 'correctly applies and displays preset options' do
        config = YAML.load_file('config/personal_information.yaml')
        questionnaire = FormBuilder::Questionnaire.from_config(config)
        
        user_responses = {
          'personal_information' => {
            'gender' => 'female',
            'ethnicity' => ['hispanic', 'white']
          }
        }
        
        output = capture_stdout { questionnaire.print(user_responses) }
        
        # Verify gender presets
        expect(output).to include('- ( ) Male (value: \'male\')')
        expect(output).to include('- (x) Female (value: \'female\')')
        expect(output).to include('- ( ) X (value: \'x\')')
        
        # Verify ethnicity presets with multiple selections
        expect(output).to include('- [x] White (value: \'white\')')
        expect(output).to include('- [ ] Black (value: \'black\')')
        expect(output).to include('- [ ] Asian (value: \'asian\')')
        expect(output).to include('- [x] Hispanic (value: \'hispanic\')')
        expect(output).to include('- [ ] Other (value: \'_\')')
        expect(output).to include('- [ ] None of the above (value: \'none_of_the_above\')')
      end
    end
  end

  describe 'Command line equivalency tests' do
    it 'produces same output as manual questionnaire creation' do
      # Simulate command: ruby questionnaire.rb --config config/personal_information.yaml --responses config/user_response.yaml
      
      # Manual method
      config = YAML.load_file('config/personal_information.yaml')
      questionnaire = FormBuilder::Questionnaire.from_config(config)
      user_responses = YAML.load_file('config/user_response.yaml')
      manual_output = capture_stdout { questionnaire.print(user_responses) }
      
      # CLI method (simulated)
      cli = QuestionnaireCLI.new
      original_argv = ARGV.dup
      ARGV.replace(['--config', 'config/personal_information.yaml', '--responses', 'config/user_response.yaml'])
      
      cli_output = capture_stdout do
        allow(cli).to receive(:exit)
        cli.run
      end
      
      ARGV.replace(original_argv)
      
      # Outputs should be identical
      expect(cli_output.strip).to eq(manual_output.strip)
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