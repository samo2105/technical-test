require 'spec_helper'

RSpec.describe FormBuilder::VisibilityCondition do
  describe '.from_config' do
    it 'creates ValueCheckCondition from config' do
      config = {
        'type' => 'value_check',
        'question_id' => 'gender',
        'value' => 'male'
      }
      
      condition = described_class.from_config(config)
      
      expect(condition).to be_a(FormBuilder::ValueCheckCondition)
      expect(condition.question_id).to eq('gender')
      expect(condition.value).to eq('male')
    end

    it 'creates AndCondition from config' do
      config = {
        'type' => 'and',
        'conditions' => [
          { 'type' => 'value_check', 'question_id' => 'q1', 'value' => 'yes' },
          { 'type' => 'value_check', 'question_id' => 'q2', 'value' => 'no' }
        ]
      }
      
      condition = described_class.from_config(config)
      
      expect(condition).to be_a(FormBuilder::AndCondition)
      expect(condition.conditions.length).to eq(2)
      expect(condition.conditions.first).to be_a(FormBuilder::ValueCheckCondition)
    end

    it 'creates OrCondition from config' do
      config = {
        'type' => 'or',
        'conditions' => [
          { 'type' => 'value_check', 'question_id' => 'q1', 'value' => 'yes' },
          { 'type' => 'value_check', 'question_id' => 'q2', 'value' => 'no' }
        ]
      }
      
      condition = described_class.from_config(config)
      
      expect(condition).to be_a(FormBuilder::OrCondition)
      expect(condition.conditions.length).to eq(2)
    end

    it 'creates NotCondition from config' do
      config = {
        'type' => 'not',
        'condition' => { 'type' => 'value_check', 'question_id' => 'q1', 'value' => 'yes' }
      }
      
      condition = described_class.from_config(config)
      
      expect(condition).to be_a(FormBuilder::NotCondition)
      expect(condition.condition).to be_a(FormBuilder::ValueCheckCondition)
    end

    it 'raises error for unknown condition type' do
      config = { 'type' => 'unknown' }
      
      expect {
        described_class.from_config(config)
      }.to raise_error(FormBuilder::ValidationError, /Unknown visibility condition type/)
    end
  end
end

RSpec.describe FormBuilder::ValueCheckCondition do
  let(:condition) { described_class.new(question_id: 'gender', value: 'male') }

  describe '#evaluate' do
    it 'returns true when value matches' do
      user_responses = { 'form1' => { 'gender' => 'male' } }
      expect(condition.evaluate(user_responses)).to be true
    end

    it 'returns false when value does not match' do
      user_responses = { 'form1' => { 'gender' => 'female' } }
      expect(condition.evaluate(user_responses)).to be false
    end

    it 'returns false when question is not answered' do
      user_responses = { 'form1' => {} }
      expect(condition.evaluate(user_responses)).to be false
    end

    it 'searches across multiple questionnaires' do
      user_responses = {
        'form1' => { 'other' => 'value' },
        'form2' => { 'gender' => 'male' }
      }
      expect(condition.evaluate(user_responses)).to be true
    end
  end
end

RSpec.describe FormBuilder::AndCondition do
  let(:condition1) { FormBuilder::ValueCheckCondition.new(question_id: 'q1', value: 'yes') }
  let(:condition2) { FormBuilder::ValueCheckCondition.new(question_id: 'q2', value: 'no') }
  let(:and_condition) { described_class.new(conditions: [condition1, condition2]) }

  describe '#evaluate' do
    it 'returns true when all conditions are true' do
      user_responses = { 'form' => { 'q1' => 'yes', 'q2' => 'no' } }
      expect(and_condition.evaluate(user_responses)).to be true
    end

    it 'returns false when any condition is false' do
      user_responses = { 'form' => { 'q1' => 'yes', 'q2' => 'yes' } }
      expect(and_condition.evaluate(user_responses)).to be false
    end

    it 'returns false when no conditions match' do
      user_responses = { 'form' => { 'q1' => 'no', 'q2' => 'yes' } }
      expect(and_condition.evaluate(user_responses)).to be false
    end
  end
end

RSpec.describe FormBuilder::OrCondition do
  let(:condition1) { FormBuilder::ValueCheckCondition.new(question_id: 'q1', value: 'yes') }
  let(:condition2) { FormBuilder::ValueCheckCondition.new(question_id: 'q2', value: 'no') }
  let(:or_condition) { described_class.new(conditions: [condition1, condition2]) }

  describe '#evaluate' do
    it 'returns true when any condition is true' do
      user_responses = { 'form' => { 'q1' => 'yes', 'q2' => 'yes' } }
      expect(or_condition.evaluate(user_responses)).to be true
    end

    it 'returns true when one condition is true' do
      user_responses = { 'form' => { 'q1' => 'no', 'q2' => 'no' } }
      expect(or_condition.evaluate(user_responses)).to be true
    end

    it 'returns false when no conditions are true' do
      user_responses = { 'form' => { 'q1' => 'no', 'q2' => 'yes' } }
      expect(or_condition.evaluate(user_responses)).to be false
    end
  end
end

RSpec.describe FormBuilder::NotCondition do
  let(:condition) { FormBuilder::ValueCheckCondition.new(question_id: 'q1', value: 'yes') }
  let(:not_condition) { described_class.new(condition: condition) }

  describe '#evaluate' do
    it 'returns false when inner condition is true' do
      user_responses = { 'form' => { 'q1' => 'yes' } }
      expect(not_condition.evaluate(user_responses)).to be false
    end

    it 'returns true when inner condition is false' do
      user_responses = { 'form' => { 'q1' => 'no' } }
      expect(not_condition.evaluate(user_responses)).to be true
    end
  end
end 