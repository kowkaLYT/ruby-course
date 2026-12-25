module Battleship
  class Board
    FLEET = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1]
    SYMBOLS = { unknown: "·", ship: "■", hit: "X", miss: "o" }

    def self.random
      board = new
      board.place_fleet
      board
    rescue PlacementError
      retry
    end

    def initialize
      @ships = []
      @shots = []
    end

    def place_fleet
      FLEET.each do |size|
        cells = possible_places(size).sample
        raise PlacementError, "Немає місця для корабля на #{size} клітинки" if cells.nil?

        place(Ship.new(cells))
      end
    end

    def place(ship)
      raise PlacementError, "Тут корабель поставити не можна" unless can_place?(ship.cells)

      @ships << ship
    end

    def shoot(cell)
      raise InvalidCoordinateError, "Координата поза полем" unless Coordinates.inside?(cell)
      raise RepeatedShotError, "У клітинку #{Coordinates.format(cell)} вже стріляли" if @shots.include?(cell)

      @shots << cell
      ship = ship_at(cell)
      return :miss if ship.nil?

      ship.hit(cell)
      ship.sunk? ? :sunk : :hit
    end

    def all_sunk?
      @ships.all?(&:sunk?)
    end

    def render(reveal: false)
      header = "   #{Coordinates::LETTERS.join(' ')}"
      rows = Coordinates::SIZE.times.map do |row|
        cells = Coordinates::SIZE.times.map { |col| SYMBOLS[state([row, col], reveal)] }
        "#{(row + 1).to_s.rjust(2)} #{cells.join(' ')}"
      end
      [header] + rows
    end

    private

    def ship_at(cell)
      @ships.find { |ship| ship.occupies?(cell) }
    end

    def state(cell, reveal)
      ship = ship_at(cell)
      if @shots.include?(cell)
        ship ? :hit : :miss
      else
        ship && reveal ? :ship : :unknown
      end
    end

    def can_place?(cells)
      cells.all? do |cell|
        Coordinates.inside?(cell) && ([cell] + Coordinates.around(cell)).none? { |near| ship_at(near) }
      end
    end

    def possible_places(size)
      range = (0...Coordinates::SIZE).to_a
      places = range.product(range).flat_map do |row, col|
        horizontal = size.times.map { |step| [row, col + step] }
        vertical = size.times.map { |step| [row + step, col] }
        [horizontal, vertical].uniq
      end
      places.select { |cells| can_place?(cells) }
    end
  end
end
