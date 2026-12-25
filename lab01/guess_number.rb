RANGE = (1..100)

def read_guess
  loop do
    print "Ваше число: "
    input = gets
    return nil if input.nil?

    number = Integer(input.strip, 10, exception: false)
    return number if number && RANGE.include?(number)

    puts "Введіть ціле число від #{RANGE.first} до #{RANGE.last}."
  end
end

def play_game(secret = rand(RANGE))
  attempts = 0
  puts "Я загадав число від #{RANGE.first} до #{RANGE.last}. Спробуйте вгадати!"

  loop do
    guess = read_guess
    return puts("\nГру перервано.") if guess.nil?

    attempts += 1

    if guess < secret
      puts "більше"
    elsif guess > secret
      puts "менше"
    else
      puts "вгадано! Кількість спроб: #{attempts}"
      return attempts
    end
  end
end

play_game if __FILE__ == $PROGRAM_NAME
