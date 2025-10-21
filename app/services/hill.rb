class Hill
  class << self
    def parse(key)
      rows = key.strip.split(/\s*;\s*/).map { |r| r.split(/\s*,\s*/).map(&:to_i) }
      n = rows.length
      raise "Matriks harus NxN" unless rows.all? { |r| r.length == n }
      rows.map { |r| r.map { |x| CryptoUtil.mod(x,26) } }
    end
    def det2(a) = CryptoUtil.mod(a[0][0]*a[1][1] - a[0][1]*a[1][0], 26)
    def det3(a)
      d = a[0][0]*(a[1][1]*a[2][2]-a[1][2]*a[2][1]) - a[0][1]*(a[1][0]*a[2][2]-a[1][2]*a[2][0]) + a[0][2]*(a[1][0]*a[2][1]-a[1][1]*a[2][0])
      CryptoUtil.mod(d,26)
    end
    def inv(matrix)
      n = matrix.length
      det = n==2 ? det2(matrix) : det3(matrix)
      inv_det = CryptoUtil.mod_inv(det,26)
      adj = Array.new(n) { Array.new(n,0) }
      if n==2
        adj = [[matrix[1][1], -matrix[0][1]], [-matrix[1][0], matrix[0][0]]]
      else
        a = matrix
        adj[0][0] =  (a[1][1]*a[2][2]-a[1][2]*a[2][1])
        adj[0][1] = -(a[1][0]*a[2][2]-a[1][2]*a[2][0])
        adj[0][2] =  (a[1][0]*a[2][1]-a[1][1]*a[2][0])
        adj[1][0] = -(a[0][1]*a[2][2]-a[0][2]*a[2][1])
        adj[1][1] =  (a[0][0]*a[2][2]-a[0][2]*a[2][0])
        adj[1][2] = -(a[0][0]*a[2][1]-a[0][1]*a[2][0])
        adj[2][0] =  (a[0][1]*a[1][2]-a[0][2]*a[1][1])
        adj[2][1] = -(a[0][0]*a[1][2]-a[0][2]*a[1][0])
        adj[2][2] =  (a[0][0]*a[1][1]-a[0][1]*a[1][0])
      end
      adj_t = Array.new(n) { |r| Array.new(n) { |c| adj[c][r] } }
      adj_t.map { |row| row.map { |x| CryptoUtil.mod(inv_det * x, 26) } }
    end
    def process(text, key, mode)
      m = parse(key)
      n = m.length
      k = mode==:encrypt ? m : inv(m)
      clean = CryptoUtil.only_letters(text)
      pad = (n - (clean.length % n)) % n
      (clean + "X"*pad).chars.each_slice(n).map do |blk|
        v = blk.map { |ch| CryptoUtil.ch2n(ch) }
        res = Array.new(n,0)
        n.times { |r| res[r] = CryptoUtil.n2ch(v.each_with_index.sum { |vv,c| k[r][c]*vv }) }
        res.join
      end.join
    end
  end
end
