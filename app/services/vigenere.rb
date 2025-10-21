class Vigenere
  extend CryptoUtil
  class << self
    def encrypt(plain, key)
      p = CryptoUtil.only_letters(plain); k = CryptoUtil.only_letters(key); raise "Kunci kosong" if k.empty?
      out = p.chars.each_with_index.map { |ch,i|
        CryptoUtil.n2ch(CryptoUtil.ch2n(ch) + CryptoUtil.ch2n(k[i % k.size]))
      }
      out.join
    end
    def decrypt(cipher, key)
      c = CryptoUtil.only_letters(cipher); k = CryptoUtil.only_letters(key); raise "Kunci kosong" if k.empty?
      out = c.chars.each_with_index.map { |ch,i|
        CryptoUtil.n2ch(CryptoUtil.ch2n(ch) - CryptoUtil.ch2n(k[i % k.size]))
      }
      out.join
    end
  end
end
