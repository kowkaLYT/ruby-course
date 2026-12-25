RAISIN = "o"
CUT = "x"

EXAMPLES = [
  "........\n..o.....\n...o....\n........",
  ".o......\n......o.\n....o...\n..o.....",
  ".o.o....\n........\n....o...\n........\n.....o..\n........"
]

def parse_cake(text)
  rows = text.tr("оОO", RAISIN).split("\n").map { |row| row.strip }.reject { |row| row.empty? }

  raise ArgumentError, "Пиріг порожній" if rows.empty?
  raise ArgumentError, "Усі рядки пирога мають бути однакової довжини" if rows.map(&:length).uniq.length > 1
  raise ArgumentError, "Дозволені лише символи «.» та «o»" unless rows.all? { |row| row.match?(/\A[.o]+\z/) }

  raisins = rows.join.count(RAISIN)
  raise ArgumentError, "Родзинок має бути від 2 до 9, а є #{raisins}" unless raisins.between?(2, 9)

  rows
end

def get_piece(rows, y, x, width, height)
  return nil if y + height > rows.length

  piece = rows[y, height].map { |row| row[x, width] }.join("\n")
  return nil if piece.include?(CUT) || piece.count(RAISIN) != 1

  piece
end

def remove_piece(rows, y, x, width, height)
  new_rows = rows.map { |row| row.dup }
  height.times { |i| new_rows[y + i][x, width] = CUT * width }
  new_rows
end

def split_cake(rows, area)
  y = rows.index { |row| row != CUT * row.length }
  return [] if y.nil?

  x = rows[y].index(/[^x]/)
  max_width = rows[y].length - x

  max_width.downto(1) do |width|
    next if area % width != 0

    height = area / width
    piece = get_piece(rows, y, x, width, height)
    next if piece.nil?

    other_pieces = split_cake(remove_piece(rows, y, x, width, height), area)
    return [piece] + other_pieces if other_pieces
  end

  nil
end

def cut_cake(text)
  rows = parse_cake(text)
  total = rows.length * rows.first.length
  raisins = rows.join.count(RAISIN)
  return [] if total % raisins != 0

  split_cake(rows, total / raisins) || []
end

def print_solution(text)
  puts "Пиріг:", text
  pieces = cut_cake(text)
  puts pieces.empty? ? "Рівно розрізати цей пиріг неможливо." : "Результат:"
  pieces.each_with_index { |piece, index| puts "шматок #{index + 1}:", piece }
  puts
end

def read_cake
  lines = []
  while (line = gets) && !line.strip.empty?
    lines << line
  end
  lines.join
end

if __FILE__ == $PROGRAM_NAME
  puts "Введіть пиріг рядок за рядком («.» - тісто, «o» - родзинка)."
  puts "Порожній рядок завершує введення. Одразу Enter - показати приклади з умови."

  begin
    text = read_cake
    text.empty? ? EXAMPLES.each { |cake| print_solution(cake) } : print_solution(text)
  rescue ArgumentError => e
    warn "Помилка: #{e.message}"
    exit 1
  end
end
