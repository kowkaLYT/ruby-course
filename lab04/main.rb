require_relative "lib/battleship"

begin
  statistics = Battleship::Statistics.new(File.join(__dir__, "stats.json"))
  Battleship::Menu.new(statistics).run
rescue Interrupt
  puts "\nДо побачення!"
end
