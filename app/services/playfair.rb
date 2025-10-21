class Playfair
  class << self
    def table(key)
      k = CryptoUtil.only_letters(key).gsub('J','I')
      seq = (k + (('A'..'Z').to_a - ['J']).join).chars.uniq.join
      t = seq.chars.each_slice(5).to_a
      pos = {}; t.each_with_index { |row,r| row.each_with_index { |ch,c| pos[ch] = [r,c] } }
      [t, pos]
    end
    def prep(text, encrypt)
      s = CryptoUtil.only_letters(text).gsub('J','I')
      return s.scan(/.{1,2}/).join unless encrypt
      out = ""; i=0
      while i < s.length
        a = s[i]; b = s[i+1]
        if b.nil?
          out << a << 'X'; i+=1
        elsif a == b
          out << a << 'X'; i+=1
        else
          out << a << b; i+=2
        end
      end
      out
    end
    def process(text, key, mode)
      t, pos = table(key)
      pairs = prep(text, mode==:encrypt).scan(/.{1,2}/)
      out = pairs.map do |pr|
        a,b = pr.chars
        ra,ca = pos[a]; rb,cb = pos[b]
        if ra == rb
          [ t[ra][(ca + (mode==:encrypt ? 1 : -1)) % 5], t[rb][(cb + (mode==:encrypt ? 1 : -1)) % 5] ]
        elsif ca == cb
          [ t[(ra + (mode==:encrypt ? 1 : -1)) % 5][ca], t[(rb + (mode==:encrypt ? 1 : -1)) % 5][cb] ]
        else
          [ t[ra][cb], t[rb][ca] ]
        end
      end
      out.join
    end
  end
end
