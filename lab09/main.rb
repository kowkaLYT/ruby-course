require_relative "event_bus"

bus = EventBus.new

bus.on_error do |event, error, id|
  puts "  [помилка] подія #{event}, підписник #{id.inspect}: #{error.message}"
end

bus.use(lambda do |payload, next_handler|
  puts "  middleware 1: додаю джерело"
  next_handler.call(payload.merge(source: "web"))
end)

bus.use(proc do |payload, next_handler|
  puts "  middleware 2: перевіряю блокування"
  payload[:blocked] ? puts("  middleware 2: зупинено") : next_handler.call(payload)
end)

bus.add_filter(:order, ->(payload) { payload[:amount].positive? })
bus.add_filter(:order, create_rate_limiter(4))

bus.subscribe(:order) { |payload| puts "  лист для #{payload[:user]} (#{payload[:source]})" }
broken_id = bus.subscribe(:order) { |_payload| raise "склад недоступний" }
bus.subscribe(:order) { |payload| puts "  рахунок на #{payload[:amount]} грн" }

publish = lambda do |title, payload|
  puts "\n#{title}"
  puts "  результат: #{bus.publish(:order, payload) ? 'оброблено' : 'відхилено'}"
end

publish.call("1. Другий підписник падає, інші працюють", { user: "Олена", amount: 500 })
publish.call("2. Фільтр відхиляє від'ємну суму", { user: "Іван", amount: -10 })
publish.call("3. Middleware зупиняє заблокованого", { user: "Бот", amount: 100, blocked: true })

bus.unsubscribe(:order, broken_id)
publish.call("4. Після unsubscribe помилок немає", { user: "Марія", amount: 300 })
publish.call("5. Остання подія в межах ліміту", { user: "Андрій", amount: 200 })
publish.call("6. Ліміт із 4 подій вичерпано", { user: "Софія", amount: 900 })

puts "\nСтатистика: #{bus.stats}"
