require "json"
require "fileutils"

module ExpenseTracker
  class Storage
    def self.read(path)
      text = File.read(path, mode: "r:BOM|UTF-8")
      raise DataError, "текст не у кодуванні UTF-8" unless text.valid_encoding?
      raise DataError, "файл порожній" if text.strip.empty?

      build_expenses(JSON.parse(text))
    rescue JSON::ParserError
      raise DataError, "некоректний JSON"
    rescue SystemCallError => e
      raise ReadError, e.message
    end

    def self.build_expenses(data)
      raise DataError, "очікувався масив витрат" unless data.is_a?(Array)

      expenses = data.each_with_index.map do |item, index|
        Expense.from_h(item)
      rescue InputError => e
        raise DataError, "запис №#{index + 1}: #{e.message}"
      end

      ids = expenses.map(&:id)
      raise DataError, "id повторюються" if ids.uniq.length != ids.length

      expenses
    end

    def initialize(path)
      @path = path
    end

    def load
      return [] unless File.exist?(@path)

      self.class.read(@path)
    end

    def save(expenses)
      temporary = "#{@path}.tmp"
      FileUtils.mkdir_p(File.dirname(@path))
      File.write(temporary, JSON.pretty_generate(expenses.map(&:to_h)))
      File.rename(temporary, @path)
    rescue SystemCallError, IOError => e
      raise SaveError, e.message
    end
  end
end
