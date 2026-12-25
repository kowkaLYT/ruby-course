require_relative "validation"

USERS = [
  { name: "Олена", age: 25, email: "olena@example.com", password: "Secret123" },
  { name: "Ян", age: 15, email: "yan.example.com", password: "abc", parent_email: "mama@example.com" },
  { name: "Марко", age: 19, email: "marko@example.com", password: "Password1" },
  { name: "Софія", age: 20, email: "sofia@example.com", password: "Qwerty2026", parent_email: "tato@example.com" }
].each(&:freeze).freeze

PRINT_ERRORS = proc do |field, messages|
  messages.each { |message| puts "  #{field}: #{message}" }
end

process_users(USERS) do |user|
  errors = validate_user(user, USER_VALIDATORS)
  valid = errors.values.all?(&:empty?)

  puts "#{user[:name]}: #{valid ? 'дані коректні' : 'є помилки'}"
  errors.each(&PRINT_ERRORS)
end

puts "\nПовний результат для другого користувача:"
p validate_user(USERS[1], USER_VALIDATORS)
