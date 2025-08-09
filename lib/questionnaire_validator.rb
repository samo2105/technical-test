require 'json-schema'

module FormBuilder
  class QuestionnaireValidator
    
    SCHEMA = {
      type: 'object',
      required: ['id', 'title', 'questions'],
      properties: {
        id: { type: 'string' },
        title: { type: 'string' },
        questions: {
          type: 'array',
          items: {
            type: 'object',
            required: ['id', 'text', 'type'],
            properties: {
              id: { type: 'string' },
              text: { type: 'string' },
              type: { 
                type: 'string',
                enum: ['text', 'checkbox', 'radio', 'dropdown', 'boolean']
              },
              min_length: { type: 'integer', minimum: 0 },
              max_length: { type: 'integer', minimum: 1 },
              options: {
                type: 'array',
                items: {
                  type: 'object',
                  required: ['label', 'value'],
                  properties: {
                    label: { type: 'string' },
                    value: { anyOf: [{ type: 'string' }, { type: 'number' }, { type: 'boolean' }] }
                  }
                }
              },
              none_of_above: { type: 'boolean' },
              other_option: { type: 'boolean' },
              preset: { 
                type: 'string',
                enum: ['ethnicities', 'genders', 'us_states', 'countries']
              },
              visibility_condition: {
                type: 'object',
                properties: {
                  type: {
                    type: 'string',
                    enum: ['value_check', 'and', 'or', 'not']
                  }
                },
                anyOf: [
                  {
                    properties: {
                      type: { const: 'value_check' },
                      question_id: { type: 'string' },
                      value: { anyOf: [{ type: 'string' }, { type: 'number' }, { type: 'boolean' }] }
                    },
                    required: ['type', 'question_id', 'value']
                  },
                  {
                    properties: {
                      type: { enum: ['and', 'or'] },
                      conditions: {
                        type: 'array',
                        items: { '$ref': '#/properties/questions/items/properties/visibility_condition' }
                      }
                    },
                    required: ['type', 'conditions']
                  },
                  {
                    properties: {
                      type: { const: 'not' },
                      condition: { '$ref': '#/properties/questions/items/properties/visibility_condition' }
                    },
                    required: ['type', 'condition']
                  }
                ]
              }
            }
          }
        }
      }
    }.freeze

    def self.validate(config)
      errors = JSON::Validator.fully_validate(SCHEMA, config)
      
      if errors.any?
        raise FormBuilder::ValidationError, "Schema validation errors: #{errors.join(', ')}"
      end

      true
    end
  end
end 