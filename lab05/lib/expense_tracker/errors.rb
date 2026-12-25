module ExpenseTracker
  class Error < StandardError; end
  class InputError < Error; end
  class NotFoundError < Error; end
  class ReadError < Error; end
  class DataError < Error; end
  class SaveError < Error; end
end
