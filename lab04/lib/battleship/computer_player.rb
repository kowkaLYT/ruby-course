module Battleship
  class ComputerPlayer
    def initialize
      range = (0...Coordinates::SIZE).to_a
      @available = range.product(range)
      @wounded = []
    end

    def choose_target
      (@wounded.empty? ? @available : finishing_targets).sample
    end

    def remember(cell, result)
      @available.delete(cell)
      return if result == :miss

      @wounded << cell
      return unless result == :sunk

      @available -= @wounded.flat_map { |hit| Coordinates.around(hit) }
      @wounded.clear
    end

    private

    def finishing_targets
      targets = @wounded.flat_map { |cell| Coordinates.beside(cell) }
      rows = @wounded.map(&:first).uniq
      cols = @wounded.map(&:last).uniq

      if @wounded.length > 1
        targets = targets.select { |row, col| rows.length == 1 ? row == rows.first : col == cols.first }
      end

      targets & @available
    end
  end
end
