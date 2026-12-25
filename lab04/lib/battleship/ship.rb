module Battleship
  class Ship
    attr_reader :cells

    def initialize(cells)
      @cells = cells
      @hits = []
    end

    def occupies?(cell)
      @cells.include?(cell)
    end

    def hit(cell)
      @hits << cell if occupies?(cell) && !@hits.include?(cell)
    end

    def sunk?
      @hits.length == @cells.length
    end
  end
end
