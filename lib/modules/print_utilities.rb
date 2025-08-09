module FormBuilder
  module PrintUtilities
    def format_value(value)
      case value
      when String
        "'#{value}'"
      else
        value.to_s
      end
    end
  end
end