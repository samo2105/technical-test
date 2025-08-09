require 'spec_helper'

RSpec.describe FormBuilder::Questionnaire do
  let(:questionnaire) do
    described_class.new(
      id: 'test_questionnaire',
      title: 'Test Questionnaire'
    )
  end

  describe '#initialize' do
    it 'creates a questionnaire with id and title' do
      expect(questionnaire.id).to eq('test_questionnaire')
      expect(questionnaire.title).to eq('Test Questionnaire')
      expect(questionnaire.questions).to eq([])
    end
  end

  describe '#add_question' do
    it 'adds a question to the questionnaire' do
      question = FormBuilder::TextQuestion.new(id: 'q1', text: 'Test question', type: 'text')
      questionnaire.add_question(question)
      
      expect(questionnaire.questions).to include(question)
      expect(questionnaire.questions.length).to eq(1)
    end
  end

  describe '#from_config' do
    let(:config) do
      {
        'id' => 'sample_questionnaire',
        'title' => 'Sample Questionnaire',
        'questions' => [
          {
            'id' => 'name',
            'text' => 'What is your name?',
            'type' => 'text',
            'min_length' => 2,
            'max_length' => 50
          },
          {
            'id' => 'gender',
            'text' => 'What is your gender?',
            'type' => 'radio',
            'preset' => 'genders'
          }
        ]
      }
    end

    it 'creates a questionnaire from configuration' do
      questionnaire = described_class.from_config(config)
      
      expect(questionnaire.id).to eq('sample_questionnaire')
      expect(questionnaire.title).to eq('Sample Questionnaire')
      expect(questionnaire.questions.length).to eq(2)
      expect(questionnaire.questions.first).to be_a(FormBuilder::TextQuestion)
      expect(questionnaire.questions.last).to be_a(FormBuilder::RadioQuestion)
    end
  end

  describe '#visible_questions' do
    before do
      question1 = FormBuilder::TextQuestion.new(id: 'q1', text: 'Always visible', type: 'text')
      question2 = FormBuilder::TextQuestion.new(
        id: 'q2', 
        text: 'Conditionally visible', 
        type: 'text',
        visibility_condition: FormBuilder::ValueCheckCondition.new(question_id: 'q1', value: 'show')
      )
      
      questionnaire.add_question(question1)
      questionnaire.add_question(question2)
    end

    it 'returns all questions when no user responses' do
      visible = questionnaire.visible_questions({})
      expect(visible.length).to eq(1) # Only unconditional question
    end

    it 'returns conditional questions when condition is met' do
      user_responses = { 'test' => { 'q1' => 'show' } }
      visible = questionnaire.visible_questions(user_responses)
      expect(visible.length).to eq(2)
    end

    it 'hides conditional questions when condition is not met' do
      user_responses = { 'test' => { 'q1' => 'hide' } }
      visible = questionnaire.visible_questions(user_responses)
      expect(visible.length).to eq(1)
    end
  end
end 