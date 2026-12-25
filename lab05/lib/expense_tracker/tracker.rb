module ExpenseTracker
  class Tracker
    def initialize(storage)
      @storage = storage
      @expenses = storage.load
    end

    def all
      @expenses.sort_by { |expense| [expense.date, expense.id] }
    end

    def filter(category: nil, from: nil, to: nil)
      raise InputError, "початкова дата пізніша за кінцеву" if from && to && from > to

      all.select do |expense|
        (category.nil? || expense.category == category) &&
          (from.nil? || expense.date >= from) &&
          (to.nil? || expense.date <= to)
      end
    end

    def find(id)
      @expenses.find { |expense| expense.id == id } || raise(NotFoundError, "витрати з id #{id} немає")
    end

    def add(date:, amount_in_kopecks:, category:, description:)
      expense = Expense.new(id: next_id(@expenses), date: date, amount_in_kopecks: amount_in_kopecks,
                            category: category, description: description)
      update_expenses(@expenses + [expense])
      expense
    end

    def delete(id)
      expense = find(id)
      update_expenses(@expenses - [expense])
      expense
    end

    def import(path)
      imported = Storage.read(path)
      used_ids = @expenses.map(&:id)
      new_id = next_id(@expenses + imported)
      added = []
      changed_ids = 0

      imported.each do |expense|
        if used_ids.include?(expense.id)
          expense = expense.with_id(new_id)
          new_id += 1
          changed_ids += 1
        end
        added << expense
      end

      update_expenses(@expenses + added)
      [added.length, changed_ids]
    end

    private

    def next_id(expenses)
      return 1 if expenses.empty?

      expenses.map(&:id).max + 1
    end

    def update_expenses(new_expenses)
      @storage.save(new_expenses)
      @expenses = new_expenses
    end
  end
end
