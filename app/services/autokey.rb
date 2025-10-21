class Autokey
  class << self
    def encrypt(plain, key)
      p = CryptoUtil.only_letters(plain); k = CryptoUtil.only_letters(key); raise "Kunci kosong" if k.empty?
      ks = (k + p)
      p.chars.each_with_index.map { |ch,i| CryptoUtil.n2ch(CryptoUtil.ch2n(ch) + CryptoUtil.ch2n(ks[i])) }.join
    end
    def decrypt(cipher, key)
      c = CryptoUtil.only_letters(cipher); k = CryptoUtil.only_letters(key); raise "Kunci kosong" if k.empty?
      ks = k.chars
      out = ""
      c.chars.each_with_index do |ch,i|
        p = CryptoUtil.n2ch(CryptoUtil.ch2n(ch) - CryptoUtil.ch2n(ks[i]))
        out << p
        ks << p
      end
      out
    end
  end
end
