module Battleship
  class Menu
    RULES = <<~TEXT
      Правила:
      - Поле 10×10: стовпці A-J, рядки 1-10. Кораблі розставляються автоматично.
      - Флот: 1 корабель на 4 клітинки, 2 - на 3, 3 - на 2, 4 - на 1.
      - Кораблі не торкаються один одного, навіть по діагоналі.
      - Після влучання той самий учасник стріляє ще раз.
      - Перемагає той, хто першим знищить усі кораблі суперника.
      Позначки: ■ корабель, X влучання, o промах, · невідома клітинка.
    TEXT

    def initialize(statistics)
      @statistics = statistics
    end

    def run
      loop do
        print_menu
        input = gets
        choice = input.nil? ? "4" : input.strip

        case choice
        when "1" then play
        when "2" then puts RULES
        when "3" then puts @statistics
        when "4" then break
        else puts "Невідома команда. Введіть число від 1 до 4."
        end
      end
      puts "\nДо побачення!"
    end

    private

    def print_menu
      puts "\nМОРСЬКИЙ БІЙ", "1. Нова гра", "2. Правила", "3. Статистика", "4. Вихід"
      print "Ваш вибір: "
    end

    def play
      case Game.new.play
      when :player then @statistics.add_win
      when :computer then @statistics.add_loss
      else puts "\nГру перервано, у статистику вона не входить."
      end
      puts @statistics
    end
  end
end
