module Battleship
  class Game
    MESSAGES = { miss: "промах", hit: "влучання!", sunk: "корабель знищено!" }

    def initialize(player_board: Board.random, computer_board: Board.random, computer: ComputerPlayer.new)
      @player_board = player_board
      @computer_board = computer_board
      @computer = computer
    end

    def play
      loop do
        return nil if player_turn == :quit
        return finish(:player) if @computer_board.all_sunk?

        computer_turn
        return finish(:computer) if @player_board.all_sunk?
      end
    end

    private

    def player_turn
      loop do
        print_boards
        print "Ваш постріл (наприклад, B7; q - вийти в меню): "
        input = gets
        return :quit if input.nil? || input.strip.downcase == "q"

        begin
          result = @computer_board.shoot(Coordinates.parse(input))
        rescue InvalidCoordinateError, RepeatedShotError => e
          puts "Помилка: #{e.message}."
          next
        end

        puts "Ви: #{MESSAGES[result]}"
        return result if result == :miss || @computer_board.all_sunk?
      end
    end

    def computer_turn
      loop do
        cell = @computer.choose_target
        result = @player_board.shoot(cell)
        @computer.remember(cell, result)
        puts "Комп'ютер стріляє в #{Coordinates.format(cell)}: #{MESSAGES[result]}"
        return if result == :miss || @player_board.all_sunk?
      end
    end

    def finish(winner)
      print_boards(reveal: true)
      puts winner == :player ? "Ви перемогли!" : "Переміг комп'ютер!"
      winner
    end

    def print_boards(reveal: false)
      left = @player_board.render(reveal: true)
      right = @computer_board.render(reveal: reveal)
      puts "\n#{'Ваше поле'.ljust(26)}Поле комп'ютера"
      left.zip(right) { |mine, enemy| puts "#{mine.ljust(26)}#{enemy}" }
    end
  end
end
