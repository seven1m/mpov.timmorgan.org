def prime?(n)
  d = 3
  while d * d <= n
    return false if n % d == 0
    d += 2
  end
  true
end

workers = ARGV.fetch(0).to_i
threads = Array.new(workers) do |i|
  Thread.new do
    count = 0
    n = 3 + 2 * i
    while n < 2_000_000
      count += 1 if prime?(n)
      n += 2 * workers
    end
    count
  end
end
puts 1 + threads.map(&:value).sum
