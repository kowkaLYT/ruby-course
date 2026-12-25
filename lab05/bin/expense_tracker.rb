require_relative "../lib/expense_tracker"

# щоб у консолі Windows читалися українські літери
if Gem.win_platform? && $stdin.tty?
  system("chcp 1251 > NUL")
  $stdin.set_encoding("Windows-1251:UTF-8")
end

path = ARGV.shift || File.expand_path("../data/expenses.json", __dir__)

begin
  tracker = ExpenseTracker::Tracker.new(ExpenseTracker::Storage.new(path))
  ExpenseTracker::CLI.new(tracker).run
rescue ExpenseTracker::DataError => e
  warn "Файл витрат #{path} пошкоджено: #{e.message}", "Файл не змінено. Виправте його та запустіть програму знову."
  exit 2
rescue ExpenseTracker::ReadError => e
  warn "Помилка читання: #{e.message}"
  exit 3
rescue Interrupt
  puts "\nДо побачення!"
end
