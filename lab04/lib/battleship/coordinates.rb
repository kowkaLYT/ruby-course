module Battleship
  module Coordinates
    SIZE = 10
    LETTERS = ("A".."J").to_a
    PATTERN = /\A(?<letter>[A-J])(?<number>10|[1-9])\z/

    def self.parse(text)
      match = PATTERN.match(text.strip.upcase)
      raise InvalidCoordinateError, "Введіть координату від A1 до J10 (латинська літера і число)" unless match

      [match[:number].to_i - 1, LETTERS.index(match[:letter])]
    end

    def self.format(cell)
      row, col = cell
      "#{LETTERS[col]}#{row + 1}"
    end

    def self.inside?(cell)
      cell.all? { |value| value.between?(0, SIZE - 1) }
    end

    def self.around(cell)
      row, col = cell
      steps = [-1, 0, 1].product([-1, 0, 1]) - [[0, 0]]
      steps.map { |dr, dc| [row + dr, col + dc] }.select { |near| inside?(near) }
    end

    def self.beside(cell)
      row, col = cell
      around(cell).select { |r, c| r == row || c == col }
    end
  end
end
