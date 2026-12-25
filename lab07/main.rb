require_relative "orders"

ORDERS = [
  { id: 1, customer: "Олена",  amount: 1500, status: "paid",      category: "electronics" },
  { id: 2, customer: "Іван",   amount: 450,  status: "pending",   category: "books" },
  { id: 3, customer: "Марія",  amount: 1000, status: "paid",      category: "clothing" },
  { id: 4, customer: "Андрій", amount: 1200, status: "cancelled", category: "books" },
  { id: 5, customer: "Софія",  amount: 700,  status: "paid",      category: "electronics" }
].each(&:freeze).freeze

DESCRIBE = proc do |order|
  "№#{order[:id]} #{order[:customer]}: #{format('%.2f', order[:amount])} грн, " \
    "#{order[:category]}, #{order[:status]}"
end

puts "Усі замовлення:"
puts process_orders(ORDERS, DESCRIBE)

puts "\nОплачені замовлення:"
puts process_orders(filter_orders(ORDERS) { |order| order[:status] == "paid" }, DESCRIBE)

puts "\nЗамовлення на електроніку понад 1000 грн:"
expensive = filter_orders(ORDERS) { |order| order[:category] == "electronics" && order[:amount] > 1000 }
puts process_orders(expensive, DESCRIBE)

discounts = {
  "10% для замовлень понад 1000" => LARGE_ORDER_DISCOUNT,
  "5% для книг" => BOOKS_DISCOUNT,
  "15% для електроніки" => ELECTRONICS_DISCOUNT
}

discounts.each do |title, rule|
  puts "\nЗнижка #{title}:"
  puts process_orders(ORDERS.map { |order| apply_discount(order, rule) }, DESCRIBE)
end

stats = order_statistics(ORDERS)
puts "\nСтатистика:"
puts "Усього замовлень: #{stats[:count]}"
puts "Оплачених: #{stats[:paid_count]}"
puts "Загальна вартість оплачених: #{format('%.2f', stats[:paid_total])} грн"
puts "Середня вартість оплачених: #{format('%.2f', stats[:paid_average])} грн"
