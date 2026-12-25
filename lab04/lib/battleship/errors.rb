module Battleship
  class Error < StandardError; end
  class InvalidCoordinateError < Error; end
  class RepeatedShotError < Error; end
  class PlacementError < Error; end
end
