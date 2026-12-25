module GradeAnalysis
  def self.average(records)
    records.sum { |record| record[:grade] }.fdiv(records.length)
  end

  def self.averages_by(records, field)
    records.group_by { |record| record[field] }
           .transform_values { |group| average(group) }
           .sort.to_h
  end

  def self.best(averages)
    averages.select { |_, value| value == averages.values.max }
  end

  def self.worst(averages)
    averages.select { |_, value| value == averages.values.min }
  end

  def self.search(records, query)
    records.select { |record| record[:name].downcase.include?(query.downcase) }
  end

  def self.report(records)
    return "Оцінок немає." if records.empty?

    students = averages_by(records, :name)
    [
      "СТАТИСТИЧНИЙ ЗВІТ",
      "Студентів: #{students.length}, оцінок: #{records.length}",
      "Загальний середній бал: #{format('%.2f', average(records))}",
      "", "Середній бал студентів:", lines(students),
      "", "Середній бал за предметами:", lines(averages_by(records, :subject)),
      "", "Найвищий середній бал:", lines(best(students)),
      "", "Найнижчий середній бал:", lines(worst(students))
    ].join("\n")
  end

  def self.lines(averages)
    averages.map { |name, value| "  #{name}: #{format('%.2f', value)}" }
  end
end
