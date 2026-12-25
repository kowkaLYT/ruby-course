SIZE = 4
BLOCK = 2
EMPTY = 0

LEVELS = {
  "1" => {
    name: "Легкий",
    puzzle: [[1, 0, 3, 4], [3, 4, 0, 2], [0, 1, 4, 3], [4, 3, 2, 0]],
    solution: [[1, 2, 3, 4], [3, 4, 1, 2], [2, 1, 4, 3], [4, 3, 2, 1]]
  },
  "2" => {
    name: "Середній",
    puzzle: [[2, 0, 0, 3], [0, 3, 0, 1], [1, 0, 3, 0], [0, 4, 0, 2]],
    solution: [[2, 1, 4, 3], [4, 3, 2, 1], [1, 2, 3, 4], [3, 4, 1, 2]]
  },
  "3" => {
    name: "Складний",
    puzzle: [[0, 1, 0, 0], [0, 0, 0, 3], [1, 0, 4, 0], [0, 2, 3, 0]],
    solution: [[3, 1, 2, 4], [2, 4, 1, 3], [1, 3, 4, 2], [4, 2, 3, 1]]
  }
}

HELP = <<~TEXT
  Хід: рядок стовпець число (наприклад, 1 2 3). Число 0 очищає клітинку.
  u - скасувати хід, h - підказка, s - статистика, q - вийти.
TEXT

def print_board(board)
  puts "\n    1 2   3 4"
  board.each_with_index do |row, index|
    puts "  +-----+-----+" if (index % BLOCK).zero?
    cells = row.map { |value| value == EMPTY ? "." : value }
    puts "#{index + 1} | #{cells[0, 2].join(' ')} | #{cells[2, 2].join(' ')} |"
  end
  puts "  +-----+-----+"
end

def block_values(board, row, col)
  top = row / BLOCK * BLOCK
  left = col / BLOCK * BLOCK
  cells = (top...top + BLOCK).to_a.product((left...left + BLOCK).to_a)
  cells.reject { |cell| cell == [row, col] }.map { |r, c| board[r][c] }
end

def rule_violation(board, row, col, number)
  row_values = board[row].reject.with_index { |_, c| c == col }
  col_values = board.map { |line| line[col] }.reject.with_index { |_, r| r == row }

  return "Число #{number} вже є в рядку #{row + 1}." if row_values.include?(number)
  return "Число #{number} вже є в стовпці #{col + 1}." if col_values.include?(number)
  return "Число #{number} вже є в цьому блоці 2×2." if block_values(board, row, col).include?(number)

  nil
end

def parse_move(input)
  numbers = input.split.map { |part| Integer(part, 10, exception: false) }
  return nil unless numbers.length == 3 && numbers.none?(&:nil?)

  row, col, number = numbers
  return nil unless row.between?(1, SIZE) && col.between?(1, SIZE) && number.between?(0, SIZE)

  [row - 1, col - 1, number]
end

def move_error(board, puzzle, row, col, number)
  return "Початкові числа змінювати заборонено." unless puzzle[row][col] == EMPTY
  return "У цій клітинці вже стоїть це значення." if board[row][col] == number
  return nil if number == EMPTY

  rule_violation(board, row, col, number)
end

def solved?(board)
  board.each_with_index.all? do |line, row|
    line.each_with_index.all? do |number, col|
      number != EMPTY && rule_violation(board, row, col, number).nil?
    end
  end
end

def undo(board, history)
  return puts("Немає ходів для скасування.") if history.empty?

  row, col, previous = history.pop
  board[row][col] = previous
  puts "Останній хід скасовано."
end

def print_hint(board, solution)
  board.each_with_index do |line, row|
    line.each_with_index do |number, col|
      next if number == solution[row][col]

      return puts("Підказка: рядок #{row + 1}, стовпець #{col + 1} - число #{solution[row][col]}.")
    end
  end
end

def print_stats(stats)
  puts "Ходів: #{stats[:moves]}, помилок: #{stats[:errors]}, підказок: #{stats[:hints]}"
end

def make_move(board, puzzle, history, stats, input)
  move = parse_move(input)
  if move.nil?
    stats[:errors] += 1
    return puts("Некоректне введення. Потрібно: рядок 1-4, стовпець 1-4, число 0-4.")
  end

  row, col, number = move
  error = move_error(board, puzzle, row, col, number)
  if error
    stats[:errors] += 1
    return puts(error)
  end

  history << [row, col, board[row][col]]
  board[row][col] = number
  stats[:moves] += 1
end

def choose_level
  loop do
    LEVELS.each { |key, level| puts "#{key} - #{level[:name]}" }
    print "Оберіть рівень (q - вийти): "
    input = gets
    return nil if input.nil? || input.strip.downcase == "q"

    level = LEVELS[input.strip]
    return level if level

    puts "Такого рівня немає."
  end
end

def play_game(level)
  puzzle = level[:puzzle]
  board = puzzle.map { |row| row.dup }
  history = []
  stats = { moves: 0, errors: 0, hints: 0 }
  puts HELP

  loop do
    print_board(board)
    if solved?(board)
      puts "Вітаємо, ви перемогли!"
      break
    end

    print "Ваш хід: "
    input = gets
    command = input.nil? ? "q" : input.strip.downcase

    case command
    when "q"
      puts "\nГру завершено достроково."
      break
    when "u" then undo(board, history)
    when "s" then print_stats(stats)
    when "h"
      stats[:hints] += 1
      print_hint(board, level[:solution])
    else
      make_move(board, puzzle, history, stats, command)
    end
  end

  print_stats(stats)
end

if __FILE__ == $PROGRAM_NAME
  puts "СУДОКУ 4×4"
  level = choose_level
  play_game(level) if level
end
