require "date"

module ExpenseTracker
  CATEGORIES = %w[food transport study entertainment other].freeze

  class Expense
    FIELDS = %w[id date amount_in_kopecks category description].freeze
    MAX_DESCRIPTION = 200

    attr_reader :id, :date, :amount_in_kopecks, :category, :description

    def self.from_h(data)
      raise InputError, "запис має бути об'єктом" unless data.is_a?(Hash)

      missing = FIELDS - data.keys
      extra = data.keys - FIELDS
      raise InputError, "немає полів: #{missing.join(', ')}" if missing.any?
      raise InputError, "невідомі поля: #{extra.join(', ')}" if extra.any?

      new(id: data["id"], date: data["date"], amount_in_kopecks: data["amount_in_kopecks"],
          category: data["category"], description: data["description"])
    end

    def self.parse_date(text)
      unless text.is_a?(String) && text.match?(/\A\d{4}-\d{2}-\d{2}\z/)
        raise InputError, "дата має бути у форматі YYYY-MM-DD"
      end

      Date.strptime(text, "%Y-%m-%d")
    rescue Date::Error
      raise InputError, "дати #{text} не існує"
    end

    def initialize(id:, date:, amount_in_kopecks:, category:, description:)
      @id = positive_integer(id, "id")
      @date = self.class.parse_date(date)
      @amount_in_kopecks = positive_integer(amount_in_kopecks, "сума")
      @category = check_category(category)
      @description = check_description(description)
    end

    def with_id(new_id)
      self.class.from_h(to_h.merge("id" => new_id))
    end

    def to_h
      {
        "id" => id,
        "date" => date.strftime("%Y-%m-%d"),
        "amount_in_kopecks" => amount_in_kopecks,
        "category" => category,
        "description" => description
      }
    end

    private

    def positive_integer(value, name)
      return value if value.is_a?(Integer) && value.positive?

      raise InputError, "#{name}: потрібне додатне ціле число"
    end

    def check_category(value)
      return value if CATEGORIES.include?(value)

      raise InputError, "категорія має бути однією з: #{CATEGORIES.join(', ')}"
    end

    def check_description(value)
      raise InputError, "опис має бути текстом" unless value.is_a?(String)

      text = value.strip
      return text if text.length.between?(1, MAX_DESCRIPTION)

      raise InputError, "опис має містити від 1 до #{MAX_DESCRIPTION} символів"
    end
  end
end
