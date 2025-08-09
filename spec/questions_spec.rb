require 'spec_helper'

RSpec.describe FormBuilder::Question do
  describe '.from_config' do
    it 'creates TextQuestion from config' do
      config = {
        'id' => 'name',
        'text' => 'What is your name?',
        'type' => 'text',
        'min_length' => 2,
        'max_length' => 50
      }
      
      question = described_class.from_config(config)
      
      expect(question).to be_a(FormBuilder::TextQuestion)
      expect(question.id).to eq('name')
      expect(question.text).to eq('What is your name?')
      expect(question.min_length).to eq(2)
      expect(question.max_length).to eq(50)
    end

    it 'creates CheckboxQuestion from config' do
      config = {
        'id' => 'interests',
        'text' => 'Select your interests',
        'type' => 'checkbox',
        'options' => [
          { 'label' => 'Reading', 'value' => 'reading' },
          { 'label' => 'Sports', 'value' => 'sports' }
        ],
        'other_option' => true
      }
      
      question = described_class.from_config(config)
      
      expect(question).to be_a(FormBuilder::CheckboxQuestion)
      expect(question.id).to eq('interests')
      expect(question.options.length).to eq(2)
      expect(question.other_option).to be true
    end

    it 'creates RadioQuestion from config' do
      config = {
        'id' => 'gender',
        'text' => 'What is your gender?',
        'type' => 'radio',
        'preset' => 'genders'
      }
      
      question = described_class.from_config(config)
      
      expect(question).to be_a(FormBuilder::RadioQuestion)
      expect(question.preset).to eq('genders')
      expect(question.options.length).to eq(3) # Male, Female, X
    end

    it 'creates DropdownQuestion from config' do
      config = {
        'id' => 'state',
        'text' => 'What state do you live in?',
        'type' => 'dropdown',
        'preset' => 'us_states'
      }
      
      question = described_class.from_config(config)
      
      expect(question).to be_a(FormBuilder::DropdownQuestion)
      expect(question.preset).to eq('us_states')
      expect(question.options.length).to eq(5)
    end

    it 'creates BooleanQuestion from config' do
      config = {
        'id' => 'married',
        'text' => 'Are you married?',
        'type' => 'boolean'
      }
      
      question = described_class.from_config(config)
      
      expect(question).to be_a(FormBuilder::BooleanQuestion)
      expect(question.id).to eq('married')
    end

    it 'raises error for unknown question type' do
      config = {
        'id' => 'unknown',
        'text' => 'Unknown question',
        'type' => 'unknown'
      }
      
      expect {
        described_class.from_config(config)
      }.to raise_error(FormBuilder::ValidationError, /Unknown question type/)
    end
  end

  describe '#configure_from_hash' do
    it 'raises NotImplementedError when called on base Question class' do
      question = described_class.new(id: 'test', text: 'Test', type: 'test')
      
      expect {
        question.configure_from_hash({})
      }.to raise_error(NotImplementedError, "Subclasses must implement the configure_from_hash method")
    end
  end

  describe '#visible?' do
    it 'returns true when no visibility condition' do
      question = FormBuilder::TextQuestion.new(id: 'q1', text: 'Test', type: 'text')
      expect(question.visible?({})).to be true
    end

    it 'evaluates visibility condition when present' do
      condition = FormBuilder::ValueCheckCondition.new(question_id: 'other', value: 'yes')
      question = FormBuilder::TextQuestion.new(
        id: 'q1', 
        text: 'Test', 
        type: 'text',
        visibility_condition: condition
      )
      
      user_responses = { 'form' => { 'other' => 'yes' } }
      expect(question.visible?(user_responses)).to be true
      
      user_responses = { 'form' => { 'other' => 'no' } }
      expect(question.visible?(user_responses)).to be false
    end
  end
end

RSpec.describe FormBuilder::TextQuestion do
  describe '#initialize' do
    it 'sets text question properties' do
      question = described_class.new(
        id: 'name',
        text: 'What is your name?',
        type: 'text',
        min_length: 2,
        max_length: 50
      )
      
      expect(question.id).to eq('name')
      expect(question.text).to eq('What is your name?')
      expect(question.type).to eq('text')
      expect(question.min_length).to eq(2)
      expect(question.max_length).to eq(50)
    end
  end
end

RSpec.describe FormBuilder::CheckboxQuestion do
  describe '#apply_preset' do
    it 'applies ethnicities preset' do
      question = described_class.new(
        id: 'ethnicity',
        text: 'Select your ethnicity',
        type: 'checkbox',
        preset: 'ethnicities'
      )
      
      expect(question.options.length).to eq(4)
      expect(question.options.first['label']).to eq('White')
      expect(question.other_option).to be true
      expect(question.none_of_above).to be true
    end
  end

  describe '#all_options' do
    it 'includes other and none of above options' do
      question = described_class.new(
        id: 'test',
        text: 'Test',
        type: 'checkbox',
        options: [{ 'label' => 'Option 1', 'value' => 'opt1' }],
        other_option: true,
        none_of_above: true
      )
      
      all_options = question.all_options
      
      expect(all_options.length).to eq(3)
      expect(all_options.last['label']).to eq('None of the above')
      expect(all_options[-2]['label']).to eq('Other')
    end
  end
end

RSpec.describe FormBuilder::RadioQuestion do
  describe '#apply_preset' do
    it 'applies genders preset' do
      question = described_class.new(
        id: 'gender',
        text: 'What is your gender?',
        type: 'radio',
        preset: 'genders'
      )
      
      expect(question.options.length).to eq(3)
      expect(question.options.map { |o| o['label'] }).to include('Male', 'Female', 'X')
    end
  end
end

RSpec.describe FormBuilder::DropdownQuestion do
  describe '#apply_preset' do
    it 'applies us_states preset' do
      question = described_class.new(
        id: 'state',
        text: 'What state?',
        type: 'dropdown',
        preset: 'us_states'
      )
      
      expect(question.options.length).to eq(5)
      expect(question.options.map { |o| o['label'] }).to include('California', 'Florida', 'New York', 'Texas', 'Washington')
    end

    it 'applies countries preset' do
      question = described_class.new(
        id: 'country',
        text: 'What country?',
        type: 'dropdown',
        preset: 'countries'
      )
      
      expect(question.options.length).to eq(3)
      expect(question.options.map { |o| o['label'] }).to include('Canada', 'Mexico', 'United States')
    end
  end
end 