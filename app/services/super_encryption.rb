class SuperEncryption
  class << self
    def process(bytes, key, mode)
      kb = key.to_s.encode('UTF-8').bytes; raise "Kunci kosong" if kb.empty?
      step1 = bytes.each_with_index.map { |b,i| mode==:encrypt ? ((b + kb[i % kb.length]) & 0xff) : ((b - kb[i % kb.length]) & 0xff) }
      s = step1.pack('C*')
      if mode == :encrypt
        trans = ColumnarTransposition.encrypt(s, key)
        trans.bytes
      else
        detrans = ColumnarTransposition.decrypt(s, key)
        detrans.bytes
      end
    end
  end
end
