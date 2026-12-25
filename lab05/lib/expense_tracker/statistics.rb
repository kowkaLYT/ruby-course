module ExpenseTracker
  module Statistics
    def self.total(expenses)
      expenses.sum(&:amount_in_kopecks)
    end

    def self.by_category(expenses)
      CATEGORIES.to_h do |category|
        [category, total(expenses.select { |expense| expense.category == category })]
      end
    end

    def self.largest(expenses)
      max = expenses.map(&:amount_in_kopecks).max
      expenses.select { |expense| expense.amount_in_kopecks == max }
    end
  end
end
