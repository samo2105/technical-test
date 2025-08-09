require 'spec_helper'
require_relative '../lib/questionnaire_validator'

RSpec.describe FormBuilder::QuestionnaireValidator do
  describe '.validate' do
    context 'with valid configurations' do
      it 'validates a minimal valid questionnaire' do
        config = YAML.load_file('spec/fixtures/schema/valid_minimal_questionnaire.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with all question types' do
        config = YAML.load_file('spec/fixtures/schema/valid_all_question_types.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with visibility conditions' do
        config = YAML.load_file('spec/fixtures/schema/valid_visibility_conditions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with complex AND visibility conditions' do
        config = YAML.load_file('spec/fixtures/schema/valid_and_conditions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with OR visibility conditions' do
        config = YAML.load_file('spec/fixtures/schema/valid_or_conditions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with NOT visibility conditions' do
        config = YAML.load_file('spec/fixtures/schema/valid_not_conditions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates questionnaire with all preset types' do
        config = YAML.load_file('spec/fixtures/schema/valid_all_presets.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end
    end

    context 'with invalid configurations' do
      it 'rejects configuration missing required id field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_missing_id.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects configuration missing required title field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_missing_title.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects configuration missing required questions field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_missing_questions.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects question missing required id field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_question_missing_id.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects question missing required text field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_question_missing_text.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects question missing required type field' do
        config = YAML.load_file('spec/fixtures/schema/invalid_question_missing_type.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects question with invalid type' do
        config = YAML.load_file('spec/fixtures/schema/invalid_question_type.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects invalid preset value' do
        config = YAML.load_file('spec/fixtures/schema/invalid_preset.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects invalid min_length (negative)' do
        config = YAML.load_file('spec/fixtures/schema/invalid_negative_min_length.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects invalid max_length (zero)' do
        config = YAML.load_file('spec/fixtures/schema/invalid_zero_max_length.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects invalid visibility condition type' do
        config = YAML.load_file('spec/fixtures/schema/invalid_condition_type.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects value_check condition missing question_id' do
        config = YAML.load_file('spec/fixtures/schema/invalid_condition_missing_question_id.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects value_check condition missing value' do
        config = YAML.load_file('spec/fixtures/schema/invalid_condition_missing_value.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects AND/OR condition missing conditions array' do
        config = YAML.load_file('spec/fixtures/schema/invalid_condition_missing_conditions.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects NOT condition missing condition' do
        config = YAML.load_file('spec/fixtures/schema/invalid_not_condition_missing_condition.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects options with missing label' do
        config = YAML.load_file('spec/fixtures/schema/invalid_option_missing_label.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end

      it 'rejects options with missing value' do
        config = YAML.load_file('spec/fixtures/schema/invalid_option_missing_value.yaml')

        expect {
          described_class.validate(config)
        }.to raise_error(FormBuilder::ValidationError, /Schema validation errors/)
      end
    end

    context 'with edge cases' do
      it 'validates questionnaire with empty questions array' do
        config = YAML.load_file('spec/fixtures/schema/edge_empty_questions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates options with different value types' do
        config = YAML.load_file('spec/fixtures/schema/edge_mixed_value_types.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates visibility condition with different value types' do
        config = YAML.load_file('spec/fixtures/schema/edge_condition_value_types.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end

      it 'validates nested visibility conditions' do
        config = YAML.load_file('spec/fixtures/schema/edge_nested_conditions.yaml')

        expect { described_class.validate(config) }.not_to raise_error
        expect(described_class.validate(config)).to be true
      end
    end
  end
end 