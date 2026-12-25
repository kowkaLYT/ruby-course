BEATS = {
  "камінь" => "ножиці",
  "ножиці" => "папір",
  "папір" => "камінь"
}

MESSAGES = {
  user: "Ви перемогли!",
  computer: "Комп'ютер переміг!",
  draw: "Нічия!"
}

def round_result(user, computer)
  return :draw if user == computer

  BEATS[user] == computer ? :user : :computer
end

def print_score(score)
  puts "Рахунок: ви - #{score[:user]}, комп'ютер - #{score[:computer]}, " \
       "нічиї - #{score[:draw]}, усього раундів - #{score.values.sum}"
end

def play_game
  score = { user: 0, computer: 0, draw: 0 }

  loop do
    print "\nКамінь, ножиці чи папір? («вихід» - завершити): "
    input = gets
    break if input.nil?

    user = input.strip.downcase
    break if user == "вихід"

    unless BEATS.key?(user)
      puts "Невідомий вибір. Введіть: #{BEATS.keys.join(', ')}."
      next
    end

    computer = BEATS.keys.sample
    result = round_result(user, computer)
    score[result] += 1

    puts "Вибір комп'ютера: #{computer.capitalize}"
    puts MESSAGES[result]
    print_score(score)
  end

  puts "\nГру завершено."
  print_score(score)
end

if __FILE__ == $PROGRAM_NAME
  # щоб у консолі Windows читалися українські літери
  if Gem.win_platform? && $stdin.tty?
    system("chcp 1251 > NUL")
    $stdin.set_encoding("Windows-1251:UTF-8")
  end

  play_game
end
