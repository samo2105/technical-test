require 'spec_helper'
require 'yaml'
require 'stringio'
require_relative '../questionnaire'

RSpec.describe QuestionnaireCLI do
  let(:cli) { described_class.new }

  describe 'CLI execution with different file combinations' do
    before do
      # Save original references
      @original_stdout = $stdout
      @original_stderr = $stderr
      @original_argv = ARGV.dup
      
      # Redirect stdout
      $stdout = StringIO.new
      $stderr = StringIO.new
      
      # Capture exit calls for tests
      allow(cli).to receive(:exit)
    end

    after do
      # Restore original outputs
      $stdout = @original_stdout
      $stderr = @original_stderr
      ARGV.replace(@original_argv)
    end

    context 'with personal information questionnaire only' do
      it 'loads and displays single questionnaire correctly' do
        ARGV.replace(['--config', 'config/personal_information.yaml', '--responses', 'config/user_response.yaml'])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        expect(output).to include('**PERSONAL INFORMATION**')
        expect(output).to include('What is your name? (text question)')
        expect(output).to include('Do you have an alias? (boolean question)')
        expect(output).to include('- (x) Yes (value: true)')
      end
    end

    context 'with situation questionnaire only' do
      it 'loads and displays single questionnaire correctly' do
        ARGV.replace(['--config', 'config/about_the_situation.yaml', '--responses', 'config/user_response.yaml'])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        expect(output).to include('**ABOUT THE SITUATION**')
        expect(output).to include('Which situation best applies to you? (radio question)')
        expect(output).to include('- (x) Domestic Violence (value: \'dv\')')
        expect(output).to include('What state do you live in? (dropdown question)')
      end
    end

    context 'with both questionnaires' do
      it 'loads and displays multiple questionnaires in order' do
        ARGV.replace(['--config', 'config/personal_information.yaml,config/about_the_situation.yaml', '--responses', 'config/user_response.yaml'])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        
        # Verify that both questionnaires are present
        expect(output).to include('**PERSONAL INFORMATION**')
        expect(output).to include('**ABOUT THE SITUATION**')
        
        # Verify order (Personal Information first)
        personal_info_pos = output.index('**PERSONAL INFORMATION**')
        situation_pos = output.index('**ABOUT THE SITUATION**')
        expect(personal_info_pos).to be < situation_pos
      end
    end

    context 'with alternative user responses' do
      it 'shows different visibility based on responses' do
        ARGV.replace(['--config', 'config/personal_information.yaml,config/about_the_situation.yaml', '--responses', 'spec/fixtures/user_response_alt.yaml'])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        
        # With have_alias: false, alias question should NOT appear
        expect(output).not_to include('What is your alias? (text question)')
        
        # With live_in_us: false, country question SHOULD appear
        expect(output).to include('What country do you live in? (dropdown question)')
        
        # With which_situation: sa and live_in_us: false, state question should NOT appear
        expect(output).not_to include('What state do you live in? (dropdown question)')
      end
    end

    context 'without responses file' do
      it 'displays questionnaires with no selected values' do
        ARGV.replace(['--config', 'config/personal_information.yaml'])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        expect(output).to include('**PERSONAL INFORMATION**')
        
        # Verify no values are selected
        expect(output).to include('- ( ) Yes (value: true)')
        expect(output).to include('- ( ) No (value: false)')
        expect(output).not_to include('- (x)')
      end
    end

    context 'with no config files specified' do
      it 'shows error message and exits' do
        ARGV.replace([])
        
        expect(cli).to receive(:exit).with(1)
        
        cli.run
        
        output = $stdout.string
        expect(output).to include('Error: You must specify at least one configuration file with --config')
      end
    end

    context 'with help option' do
      it 'displays help and exits' do
        ARGV.replace(['--help'])
        
        expect(cli).to receive(:exit)
        
        cli.run
        
        output = $stdout.string
        expect(output).to include('Usage: ruby questionnaire.rb')
        expect(output).to include('--config')
        expect(output).to include('--responses')
      end
    end
  end

  describe 'Response file loading' do
    before do
      @original_stdout = $stdout
      @original_stderr = $stderr
      @original_argv = ARGV.dup
      
      $stdout = StringIO.new
      $stderr = StringIO.new
      
      allow(cli).to receive(:exit)
    end

    after do
      $stdout = @original_stdout
      $stderr = @original_stderr
      ARGV.replace(@original_argv)
    end

    it 'handles missing response file gracefully' do
      ARGV.replace(['--config', 'config/personal_information.yaml', '--responses', 'config/non_existent_responses.yaml'])
      
      expect { cli.run }.not_to raise_error
      
      output = $stdout.string
      expect(output).to include('**PERSONAL INFORMATION**')
    end

    it 'handles empty response file' do
      empty_response_file = 'config/empty_responses.yaml'
      File.write(empty_response_file, '')
      
      begin
        ARGV.replace(['--config', 'config/personal_information.yaml', '--responses', empty_response_file])
        
        expect { cli.run }.not_to raise_error
        
        output = $stdout.string
        expect(output).to include('**PERSONAL INFORMATION**')
      ensure
        File.delete(empty_response_file) if File.exist?(empty_response_file)
      end
    end
  end

  describe 'Multiple configuration files handling' do
    before do
      @original_stdout = $stdout
      @original_stderr = $stderr
      @original_argv = ARGV.dup
      
      $stdout = StringIO.new
      $stderr = StringIO.new
      
      allow(cli).to receive(:exit)
    end

    after do
      $stdout = @original_stdout
      $stderr = @original_stderr
      ARGV.replace(@original_argv)
    end

    it 'processes configuration files in specified order' do
      ARGV.replace(['--config', 'config/about_the_situation.yaml,config/personal_information.yaml', '--responses', 'config/user_response.yaml'])
      
      expect { cli.run }.not_to raise_error
      
      output = $stdout.string
      
      # Verify reversed order (Situation first, then Personal)
      situation_pos = output.index('**ABOUT THE SITUATION**')
      personal_info_pos = output.index('**PERSONAL INFORMATION**')
      expect(situation_pos).to be < personal_info_pos
    end

    it 'handles spaces in configuration file parameter' do
      ARGV.replace(['--config', ' config/personal_information.yaml , config/about_the_situation.yaml '])
      
      expect { cli.run }.not_to raise_error
      
      output = $stdout.string
      expect(output).to include('**PERSONAL INFORMATION**')
      expect(output).to include('**ABOUT THE SITUATION**')
    end
  end

  describe 'Edge cases and robustness' do
    before do
      @original_stdout = $stdout
      @original_stderr = $stderr
      @original_argv = ARGV.dup
      
      $stdout = StringIO.new
      $stderr = StringIO.new
      
      allow(cli).to receive(:exit)
    end

    after do
      $stdout = @original_stdout
      $stderr = @original_stderr
      ARGV.replace(@original_argv)
    end

    it 'handles very long configuration file lists' do
      # Create long list of valid files
      config_list = Array.new(3) { 'config/personal_information.yaml' }.join(',')
      ARGV.replace(['--config', config_list])
      
      expect { cli.run }.not_to raise_error
      
      output = $stdout.string
      # Should show the same questionnaire 3 times
      expect(output.scan(/\*\*PERSONAL INFORMATION\*\*/).length).to eq(3)
    end
  end
end 