class ColumnarTransposition
  class << self
    def order(key)
      k = CryptoUtil.only_letters(key)
      raise "Kunci kolom kosong" if k.empty?
      pairs = k.chars.each_with_index.map { |ch,i| [ch,i] }
      sorted = pairs.sort_by { |ch,i| [ch, i] } # stable
      order = Array.new(k.length)
      sorted.each_with_index { |(_ch,i), rank| order[i] = rank }
      order
    end
    def encrypt(text, key)
      ord = order(key); cols=ord.length; rows=(text.length.to_f/cols).ceil
      grid = Array.new(rows) { Array.new(cols, 'X') }
      idx=0
      rows.times do |r|
        cols.times do |c|
          grid[r][c] = (idx < text.length) ? text[idx] : 'X'; idx+=1
        end
      end
      out = ""
      cols.times do |rank|
        c = ord.index(rank)
        rows.times { |r| out << grid[r][c] }
      end
      out
    end
    def decrypt(text, key)
      ord = order(key); cols=ord.length; rows=(text.length.to_f/cols).ceil
      grid = Array.new(rows) { Array.new(cols, '') }
      idx=0
      cols.times do |rank|
        c = ord.index(rank)
        rows.times { |r| grid[r][c] = text[idx] || ''; idx+=1 }
      end
      out = ""; rows.times { |r| cols.times { |c| out << grid[r][c] } }
      out.gsub(/X+$/,'')
    end
  end
end
