module ExpenseTracker
  class CLI
    MENU = <<~TEXT

      EXPENSE TRACKER
      1. Додати витрату
      2. Усі витрати
      3. Фільтр за категорією та періодом
      4. Видалити витрату
      5. Статистика
      6. Імпорт із JSON
      0. Вихід
    TEXT

    class InputClosed < StandardError; end

    def initialize(tracker)
      @tracker = tracker
    end

    def run
      loop do
        puts MENU
        choice = ask("Ваш вибір")
        break if choice == "0"

        perform(choice)
      end
      puts "До побачення!"
    rescue InputClosed
      puts "\nДо побачення!"
    end

    private

    def perform(choice)
      case choice
      when "1" then add
      when "2" then show_all
      when "3" then show_filtered
      when "4" then delete
      when "5" then show_statistics
      when "6" then import
      else raise InputError, "невідома команда «#{choice}»"
      end
    rescue SaveError => e
      puts "Зміни НЕ збережено: #{e.message}. Список залишився попереднім."
    rescue DataError, ReadError => e
      puts "Імпорт не виконано: #{e.message}. Наявні записи не змінено."
    rescue Error => e
      puts "Помилка: #{e.message}."
    end

    def add
      date = ask("Дата (YYYY-MM-DD)")
      Expense.parse_date(date)
      amount = ask_integer("Сума в копійках")
      raise InputError, "сума: потрібне додатне ціле число" unless amount.positive?

      category = ask_category
      raise InputError, "категорію не вказано" if category.nil?

      expense = @tracker.add(date: date, amount_in_kopecks: amount, category: category,
                             description: ask("Опис"))
      puts "Додано витрату №#{expense.id} на #{money(expense.amount_in_kopecks)}."
    end

    def show_all
      print_with_total(@tracker.all)
    end

    def show_filtered
      puts "Enter - пропустити умову."
      category = ask_category
      from, to = ask_period
      print_with_total(@tracker.filter(category: category, from: from, to: to))
    end

    def delete
      expense = @tracker.find(ask_integer("id витрати"))
      print_table([expense])
      return puts("Видалення скасовано.") unless ask("Видалити? (y - так, інше - ні)").downcase == "y"

      @tracker.delete(expense.id)
      puts "Витрату №#{expense.id} видалено."
    end

    def show_statistics
      expenses = @tracker.all
      puts "Витрат ще немає." if expenses.empty?
      puts "Загальна сума: #{money(Statistics.total(expenses))}", "За категоріями:"
      Statistics.by_category(expenses).each { |name, sum| puts "  #{name.ljust(14)}#{money(sum)}" }

      unless expenses.empty?
        puts "Найбільша витрата:"
        print_table(Statistics.largest(expenses))
      end

      puts "Сума за період (Enter - без обмеження):"
      from, to = ask_period
      print_with_total(@tracker.filter(from: from, to: to))
    end

    def import
      added, renumbered = @tracker.import(ask("Шлях до JSON-файла"))
      puts "Імпортовано записів: #{added}."
      puts "Нові id отримали: #{renumbered} (їхні id вже були зайняті)." if renumbered.positive?
    end

    def ask(question)
      print "#{question}: "
      (gets || raise(InputClosed)).strip
    end

    def ask_integer(question)
      Integer(ask(question), 10)
    rescue ArgumentError
      raise InputError, "потрібне ціле число"
    end

    def ask_category
      category = ask("Категорія (#{CATEGORIES.join(', ')})").downcase
      return nil if category.empty?
      return category if CATEGORIES.include?(category)

      raise InputError, "невідома категорія «#{category}»"
    end

    def ask_period
      ["Від дати", "До дати"].map do |question|
        text = ask("#{question} (YYYY-MM-DD)")
        text.empty? ? nil : Expense.parse_date(text)
      end
    end

    def money(kopecks)
      format("%d.%02d грн", kopecks / 100, kopecks % 100)
    end

    def print_with_total(expenses)
      expenses.empty? ? puts("Витрат не знайдено.") : print_table(expenses)
      puts "Разом: #{money(Statistics.total(expenses))}"
    end

    def print_table(expenses)
      puts "#{'id'.rjust(5)}  #{'дата'.ljust(10)}  #{'сума'.rjust(14)}  #{'категорія'.ljust(13)}  опис"
      expenses.each do |expense|
        puts "#{expense.id.to_s.rjust(5)}  #{expense.date}  #{money(expense.amount_in_kopecks).rjust(14)}  " \
             "#{expense.category.ljust(13)}  #{expense.description}"
      end
    end
  end
end
