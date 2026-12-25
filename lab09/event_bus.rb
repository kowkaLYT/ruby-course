class EventBus
  def initialize
    @subscribers = Hash.new { |hash, event| hash[event] = {} }
    @filters = Hash.new { |hash, event| hash[event] = [] }
    @middleware = []
    @error_handler = nil
    @next_id = 1
    @results = []
  end

  def subscribe(event, &block)
    raise ArgumentError, "Потрібен блок-обробник" if block.nil?

    id = @next_id
    @next_id += 1
    @subscribers[event][id] = block
    id
  end

  def unsubscribe(event, id)
    !@subscribers[event].delete(id).nil?
  end

  def add_filter(event, predicate)
    @filters[event] << predicate
  end

  def use(middleware)
    @middleware << middleware
  end

  def on_error(&block)
    @error_handler = block
  end

  def publish(event, payload)
    @results << :published
    delivered = false

    last_handler = lambda do |data|
      delivered = true
      call_subscribers(event, data)
    end

    begin
      run_middleware(0, payload, last_handler) if allowed?(event, payload)
    rescue StandardError => e
      handle_error(event, e, nil)
    end

    @results << :rejected unless delivered
    delivered
  end

  def stats
    {
      published: @results.count(:published),
      success: @results.count(:success),
      error: @results.count(:error),
      rejected: @results.count(:rejected)
    }
  end

  private

  def allowed?(event, payload)
    @filters[event].all? { |filter| filter.call(payload) }
  end

  def run_middleware(index, payload, last_handler)
    return last_handler.call(payload) if index == @middleware.length

    next_handler = ->(data) { run_middleware(index + 1, data, last_handler) }
    @middleware[index].call(payload, next_handler)
  end

  def call_subscribers(event, payload)
    @subscribers[event].dup.each do |id, handler|
      handler.call(payload)
      @results << :success
    rescue StandardError => e
      handle_error(event, e, id)
    end
  end

  def handle_error(event, error, id)
    @results << :error
    @error_handler.call(event, error, id) if @error_handler
  end
end

def create_rate_limiter(limit)
  count = 0

  lambda do |_payload = nil|
    next false if count >= limit

    count += 1
    true
  end
end
