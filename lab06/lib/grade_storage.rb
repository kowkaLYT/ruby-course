require "csv"

module GradeStorage
  class DataError < StandardError; end

  HEADERS = %w[name subject grade].freeze

  def self.load(path)
    text = File.read(path, mode: "r:BOM|UTF-8")
    raise DataError, "файл не у кодуванні UTF-8" unless text.valid_encoding?
    return [] if text.strip.empty?

    table = CSV.parse(text, headers: true, skip_blanks: true)
    unless table.headers == HEADERS
      raise DataError, "перший рядок має бути «#{HEADERS.join(',')}»"
    end

    build_records(table)
  rescue CSV::MalformedCSVError => e
    raise DataError, "некоректний CSV: #{e.message}"
  end

  def self.build_records(table)
    errors = []
    records = table.each_with_index.map do |row, index|
      raise ArgumentError, "зайві поля" if row.fields.length > HEADERS.length

      build_record(row["name"], row["subject"], row["grade"])
    rescue ArgumentError => e
      errors << "запис №#{index + 1}: #{e.message}"
      nil
    end
    raise DataError, errors.join("; ") if errors.any?

    records
  end
  private_class_method :build_records

  def self.build_record(name, subject, grade)
    { name: parse_text(name, "ім'я"), subject: parse_text(subject, "предмет"), grade: parse_grade(grade) }
  end

  def self.parse_text(value, title)
    text = value.to_s.strip
    raise ArgumentError, "#{title} не може бути порожнім" if text.empty?

    text
  end

  def self.parse_grade(value)
    grade = Integer(value.to_s.strip, 10, exception: false)
    return grade if grade && grade.between?(0, 100)

    raise ArgumentError, "оцінка має бути цілим числом від 0 до 100"
  end

  def self.save(path, records)
    text = CSV.generate do |csv|
      csv << HEADERS
      records.each { |record| csv << record.values_at(:name, :subject, :grade) }
    end
    File.write("#{path}.tmp", text)
    File.rename("#{path}.tmp", path)
  end
end
