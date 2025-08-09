# Form Builder

A flexible and configurable system for building dynamic questionnaires with complex visibility conditions.

## Features

### Supported Question Types

1. **Text Question** - With minimum and maximum length validation
2. **Checkbox Question** - With multiple options, "None of the above" and "Other" option
3. **Radio Question** - Single selection with predefined options
4. **Dropdown Question** - Dropdown list with options
5. **Boolean Question** - Yes/No

### Predefined Options (Presets)

- **Ethnicities**: White, Black, Asian, Hispanic (for checkbox)
- **Genders**: Male, Female, X (for radio)
- **US States**: California, Florida, New York, Texas, Washington (for dropdown)
- **Countries**: Canada, Mexico, United States (for dropdown)

### Visibility Conditions

- **Value Check**: Checks if a response matches a specific value
- **AND Condition**: All conditions must be true
- **OR Condition**: At least one condition must be true
- **NOT Condition**: The condition must be false

## Installation

1. Install dependencies:
```bash
bundle install
```

2. Run tests:
```bash
bundle exec rspec
```

## Usage

### Command Line

```bash
ruby questionnaire.rb --config config/personal_information.yaml,config/about_the_situation.yaml --responses config/user_response.yaml
```

### Programmatic API

```ruby
require_relative 'lib/form_builder'

# Load questionnaire from configuration
config = YAML.load_file('config/personal_information.yaml')
questionnaire = FormBuilder::Questionnaire.from_config(config)

# User responses
user_responses = {
  'personal_information' => {
    'name' => 'Ubba Huang',
    'have_alias' => true
  }
}

# Print questionnaire
questionnaire.print(user_responses)
```

## YAML Configuration Structure

```yaml
id: my_questionnaire
title: My Questionnaire
questions:
  - id: name
    text: What is your name?
    type: text
    min_length: 2
    max_length: 50
    
  - id: gender
    text: What is your gender?
    type: radio
    preset: genders
    
  - id: state
    text: What state do you live in?
    type: dropdown
    preset: us_states
    visibility_condition:
      type: value_check
      question_id: live_in_us
      value: true
```

## JSON Schema Validation

The system includes automatic JSON schema validation to ensure questionnaire configurations are valid.

## Project Structure

```
├── lib/
│   ├── form_builder.rb          # Main module
│   ├── questionnaire.rb         # Questionnaire class
│   ├── question.rb              # Question classes
│   ├── visibility_condition.rb  # Visibility conditions
│   ├── terminal_printer.rb      # Terminal printer
│   └── questionnaire_validator.rb # JSON Schema validator
├── config/                      # Production configuration files
│   ├── personal_information.yaml
│   ├── about_the_situation.yaml
│   └── user_response.yaml
├── spec/                        # RSpec tests
│   ├── fixtures/                # Test fixture files
│   │   ├── test_complex_conditions.yaml
│   │   ├── test_responses_student.yaml
│   │   ├── test_responses_professional.yaml
│   │   └── user_response_alt.yaml
│   └── *_spec.rb               # Test files
├── questionnaire.rb             # Main CLI script
├── Gemfile
└── README.md
```

## Terminal Format Examples

**PERSONAL INFORMATION**

1. What is your name? (text question)
   You can enter at least <10> characters and at most <100> characters.

2. Do you have an alias? (boolean question)
   - (x) Yes (value: true)
   - ( ) No (value: false)

3. What is your alias? (text question)
   You can enter at most <200> characters.
   <Visible> have_alias: true

4. What is your gender? (radio question)
  - ( ) Male (value: 'male')
  - ( ) Female (value: 'female')
  - ( ) X (value: 'x')

5. Select all that apply. (checkbox question)
  - [ ] White (value: 'white')
  - [ ] Black (value: 'black')
  - [ ] Asian (value: 'asian')
  - [ ] Hispanic (value: 'hispanic')
  - [ ] Other (value: '_')
  - [ ] None of the above (value: 'none_of_the_above')

## Testing

Run the complete test suite:

```bash
bundle exec rspec
```

Run specific tests:

```bash
bundle exec rspec spec/questionnaire_spec.rb
bundle exec rspec spec/question_spec.rb
bundle exec rspec spec/visibility_condition_spec.rb
bundle exec rspec spec/integration_spec.rb
bundle exec rspec spec/complex_scenarios_spec.rb
bundle exec rspec spec/output_verification_spec.rb
bundle exec rspec spec/cli_spec.rb
```

## CLI Options

```bash
Usage: ruby questionnaire.rb [options]
        --config CONFIG_FILES        Configuration files separated by commas
        --responses RESPONSES_FILE   User responses file
    -h, --help                       Show this help
```

## Examples

### Basic Usage
```bash
ruby questionnaire.rb --config config/personal_information.yaml --responses config/user_response.yaml
```

### Multiple Questionnaires
```bash
ruby questionnaire.rb --config config/personal_information.yaml,config/about_the_situation.yaml --responses config/user_response.yaml
```

### Alternative Responses
```bash
ruby questionnaire.rb --config config/personal_information.yaml --responses spec/fixtures/user_response_alt.yaml
```

### Complex Conditions Testing
```bash
ruby questionnaire.rb --config spec/fixtures/test_complex_conditions.yaml --responses spec/fixtures/test_responses_student.yaml
``` 