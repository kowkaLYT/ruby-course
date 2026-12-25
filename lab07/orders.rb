def filter_orders(orders, &condition)
  orders.select(&condition)
end

def reduce_amount(amount, percent)
  (amount * (100 - percent) / 100.0).round(2)
end

LARGE_ORDER_DISCOUNT = lambda do |order|
  order[:amount] > 1000 ? reduce_amount(order[:amount], 10) : order[:amount]
end

BOOKS_DISCOUNT = lambda do |order|
  order[:category] == "books" ? reduce_amount(order[:amount], 5) : order[:amount]
end

ELECTRONICS_DISCOUNT = lambda do |order|
  order[:category] == "electronics" ? reduce_amount(order[:amount], 15) : order[:amount]
end

def apply_discount(order, rule)
  order.merge(amount: rule.call(order))
end

def process_orders(orders, operation)
  orders.map { |order| operation.call(order) }
end

def order_statistics(orders)
  paid = orders.select { |order| order[:status] == "paid" }
  total = paid.map { |order| order[:amount] }.reduce(0) { |sum, amount| sum + amount }

  {
    count: orders.length,
    paid_count: paid.length,
    paid_total: total,
    paid_average: paid.empty? ? 0 : total.fdiv(paid.length).round(2)
  }
end
