class ExtendedVigenere
  class << self
    def process(bytes, key, mode)
      kb = key.to_s.encode('UTF-8').bytes; raise "Kunci kosong" if kb.empty?
      bytes.map.with_index do |b,i|
        k = kb[i % kb.length]
        mode == :encrypt ? ((b + k) & 0xff) : ((b - k) & 0xff)
      end
    end
  end
end
