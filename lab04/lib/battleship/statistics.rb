require "json"

module Battleship
  class Statistics
    attr_reader :wins, :losses

    def initialize(path)
      @path = path
      @wins = 0
      @losses = 0
      load
    end

    def add_win
      @wins += 1
      save
    end

    def add_loss
      @losses += 1
      save
    end

    def to_s
      "Перемоги: #{@wins}, поразки: #{@losses}"
    end

    private

    def load
      data = JSON.parse(File.read(@path, encoding: "UTF-8"))
      values = data.is_a?(Hash) ? data.values_at("wins", "losses") : []
      unless values.length == 2 && values.all? { |value| value.is_a?(Integer) && value >= 0 }
        return warn("Файл статистики пошкоджено, рахунок почнеться з нуля.")
      end

      @wins, @losses = values
    rescue Errno::ENOENT
      nil
    rescue JSON::ParserError, SystemCallError => e
      warn "Не вдалося прочитати статистику: #{e.class}. Рахунок почнеться з нуля."
    end

    def save
      File.write(@path, JSON.pretty_generate({ wins: @wins, losses: @losses }))
    rescue SystemCallError => e
      warn "Не вдалося зберегти статистику: #{e.message}"
    end
  end
end
