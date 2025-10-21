class Affine
  class << self
    def encrypt(plain, a, b)
      p = CryptoUtil.only_letters(plain)
      raise "a harus koprima 26" unless CryptoUtil.egcd(a,26).first % 26 == 1
      p.chars.map { |ch| CryptoUtil.n2ch(a * CryptoUtil.ch2n(ch) + b) }.join
    end
    def decrypt(cipher, a, b)
      c = CryptoUtil.only_letters(cipher)
      inv = CryptoUtil.mod_inv(a,26)
      c.chars.map { |ch| CryptoUtil.n2ch(inv * (CryptoUtil.ch2n(ch) - b)) }.join
    end
  end
end
