NAME_RULE = lambda do |value|
  "Ім'я повинно містити від 3 до 30 символів" unless value.is_a?(String) && value.strip.length.between?(3, 30)
end

AGE_RULE = lambda do |value|
  "Вік повинен бути від 18 до 100" unless value.is_a?(Integer) && value.between?(18, 100)
end

EMAIL_RULE = lambda do |value|
  "Некоректний email" unless value.is_a?(String) && value.match?(/\A[^@\s]+@[^@\s.]+(\.[^@\s.]+)+\z/)
end

DIGIT_RULE = lambda do |value|
  "Потрібна хоча б одна цифра" unless value.to_s.match?(/\d/)
end

UPPERCASE_RULE = lambda do |value|
  "Потрібна хоча б одна велика літера" unless value.to_s.match?(/\p{Lu}/)
end

def create_min_length_validator(length)
  lambda do |value|
    "Мінімальна довжина - #{length} символів" unless value.is_a?(String) && value.length >= length
  end
end

PARENT_EMAIL_RULES = lambda do |user|
  user[:age].is_a?(Integer) && user[:age] < 21 ? [EMAIL_RULE] : []
end

USER_VALIDATORS = {
  name: [NAME_RULE],
  age: [AGE_RULE],
  email: [EMAIL_RULE],
  password: [create_min_length_validator(8), DIGIT_RULE, UPPERCASE_RULE],
  parent_email: PARENT_EMAIL_RULES
}.freeze

def validate(value, rules)
  rules.map { |rule| rule.call(value) }.compact
end

def validate_user(user, validators)
  validators.to_h do |field, rules|
    rules = rules.call(user) if rules.respond_to?(:call)
    [field, validate(user[field], rules)]
  end
end

def process_users(users)
  users.each { |user| yield user }
end
