def fib(n)
  return n if n < 2
  fib(n - 1) + fib(n - 2)
end

workers = ARGV.fetch(0).to_i
threads = Array.new(workers) do
  Thread.new do
    total = 0
    (24 / workers).times { total += fib(30) }
    total
  end
end
puts threads.map(&:value).sum
