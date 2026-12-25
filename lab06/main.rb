require_relative "lib/grade_storage"
require_relative "lib/grade_analysis"

REPORT_PATH = File.join(__dir__, "report.txt")

MENU = <<~TEXT

  УСПІШНІСТЬ СТУДЕНТІВ
  1. Усі оцінки
  2. Середній бал студентів
  3. Найвищий і найнижчий середній бал
  4. Середній бал за предметами
  5. Пошук студента
  6. Зберегти звіт у report.txt
  7. Додати оцінку
  8. Редагувати оцінку
  9. Видалити оцінку
  0. Вихід
TEXT

def ask(question)
  print "#{question}: "
  input = gets
  throw :exit if input.nil?

  input.strip
end

def print_records(records)
  return puts("Оцінок не знайдено.") if records.empty?

  records.each_with_index do |record, index|
    puts "#{(index + 1).to_s.rjust(3)}. #{record[:name]} | #{record[:subject]} | #{record[:grade]}"
  end
end

def print_averages(title, averages)
  puts title, averages.empty? ? "  немає даних" : GradeAnalysis.lines(averages)
end

def ask_index(records)
  raise ArgumentError, "список порожній" if records.empty?

  print_records(records)
  number = Integer(ask("Номер оцінки"), 10, exception: false)
  return number - 1 if number && number.between?(1, records.length)

  raise ArgumentError, "немає оцінки з таким номером"
end

def search(records)
  query = GradeStorage.parse_text(ask("Ім'я або його частина"), "ім'я")
  found = GradeAnalysis.search(records, query)
  print_records(found)
  print_averages("Середній бал:", GradeAnalysis.averages_by(found, :name)) if found.any?
end

def save_report(records)
  report = GradeAnalysis.report(records)
  File.write(REPORT_PATH, "#{report}\n")
  puts report, "", "Звіт збережено: #{REPORT_PATH}"
end

def add(records)
  records + [GradeStorage.build_record(ask("Ім'я"), ask("Предмет"), ask("Оцінка (0-100)"))]
end

def edit(records)
  index = ask_index(records)
  grade = GradeStorage.parse_grade(ask("Нова оцінка (0-100)"))
  records.each_with_index.map { |record, i| i == index ? record.merge(grade: grade) : record }
end

def remove(records)
  index = ask_index(records)
  return records unless ask("Видалити? (y - так, інше - ні)").downcase == "y"

  records.reject.with_index { |_, i| i == index }
end

def perform(choice, records, path)
  averages = GradeAnalysis.averages_by(records, :name)

  case choice
  when "1" then print_records(records)
  when "2" then print_averages("Середній бал студентів:", averages)
  when "3"
    print_averages("Найвищий:", GradeAnalysis.best(averages))
    print_averages("Найнижчий:", GradeAnalysis.worst(averages))
  when "4" then print_averages("Середній бал за предметами:", GradeAnalysis.averages_by(records, :subject))
  when "5" then search(records)
  when "6" then save_report(records)
  when "7" then return save_changes(path, records, add(records))
  when "8" then return save_changes(path, records, edit(records))
  when "9" then return save_changes(path, records, remove(records))
  else puts "Невідома команда. Введіть число від 0 до 9."
  end

  records
end

def save_changes(path, old_records, new_records)
  if new_records == old_records
    puts "Змін немає."
  else
    GradeStorage.save(path, new_records)
    puts "Зміни збережено."
  end
  new_records
end

def run_menu(path, records)
  loop do
    puts MENU
    choice = ask("Ваш вибір")
    break if choice == "0"

    begin
      records = perform(choice, records, path)
    rescue ArgumentError => e
      puts "Помилка: #{e.message}."
    rescue SystemCallError, IOError => e
      puts "Помилка файла, зміни не збережено: #{e.message}"
    end
  end
end

def load_records(path)
  records = GradeStorage.load(path)
  puts "У файлі ще немає оцінок." if records.empty?
  records
rescue Errno::ENOENT
  puts "Файл #{path} не знайдено. Він з'явиться після додавання першої оцінки."
  []
end

if __FILE__ == $PROGRAM_NAME
  # щоб у консолі Windows читалися українські літери
  if Gem.win_platform? && $stdin.tty?
    system("chcp 1251 > NUL")
    $stdin.set_encoding("Windows-1251:UTF-8")
  end

  path = ARGV.shift || File.join(__dir__, "data", "students.csv")

  begin
    records = load_records(path)
    catch(:exit) { run_menu(path, records) }
    puts "\nДо побачення!"
  rescue GradeStorage::DataError => e
    warn "Некоректні дані у файлі #{path}: #{e.message}", "Файл не змінено."
    exit 2
  rescue SystemCallError => e
    warn "Не вдалося прочитати файл: #{e.message}"
    exit 3
  rescue Interrupt
    puts "\nДо побачення!"
  end
end
