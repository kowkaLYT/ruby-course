def word_stats(text)
  words = text.scan(/[\p{L}\p{N}]+(?:['’ʼ-][\p{L}\p{N}]+)*/)

  {
    count: words.length,
    longest: words.max_by { |word| word.length },
    unique: words.map { |word| word.downcase }.uniq.length
  }
end

if __FILE__ == $PROGRAM_NAME
  # щоб у консолі Windows читалися українські літери
  if Gem.win_platform? && $stdin.tty?
    system("chcp 1251 > NUL")
    $stdin.set_encoding("Windows-1251:UTF-8")
  end

  print "Введіть текст: "
  text = gets.to_s.strip
  stats = word_stats(text)

  if stats[:count].zero?
    puts "У тексті немає слів."
  else
    puts "Слів: #{stats[:count]}, найдовше: #{stats[:longest]}, унікальних: #{stats[:unique]}"
  end
end
