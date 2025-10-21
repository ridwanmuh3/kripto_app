class Enigma
  ROTORS = {
    'I'=>  { wiring: 'EKMFLGDQVZNTOWYHXUSPAIBRCJ', notch: 'Q' },
    'II'=> { wiring: 'AJDKSIRUXBLHWTMCQGZNPYFVOE', notch: 'E' },
    'III'=>{ wiring: 'BDFHJLCPRTXVZNYEIWGAKMUSQO', notch: 'V' },
    'IV'=> { wiring: 'ESOVPZJAYQUIRHXLNFTGKDCMWB', notch: 'J' },
    'V'=>  { wiring: 'VZBRGITYUPSDNHLXAWMJQOFECK', notch: 'Z' }
  }
  REFLECTORS = {
    'B'=>'YRUHQSLDPXNGOKMIEBFZCWVJAT',
    'C'=>'FVPJIAOYEDRZXWGCTKUQSBNMHL'
  }
  class << self
    def process(text, settings)
      rot = settings[:rotors] || %w[I II III]
      ref = settings[:reflector] || 'B'
      rings = settings[:rings] || [0,0,0]
      pos = settings[:positions] || [0,0,0]
      plugs = (settings[:plugs] || [])
      plug_map = plugs.flat_map { |a,b| [[a,b],[b,a]] }.to_h

      clean = CryptoUtil.only_letters(text)
      out = ""
      clean.chars.each do |ch|
        pos = step(pos, rot)
        out << enc_letter(ch, rot, ref, pos, rings, plug_map)
      end
      out
    end
    def step(p, rot)
      notch0 = ROTORS[rot[2]][:notch].ord - 65
      notch1 = ROTORS[rot[1]][:notch].ord - 65
      p2,p1,p0 = p
      will_mid = (p0 == notch0) || (p1 == notch1)
      p1 = (p1 + 1) % 26 if p0 == notch0
      p1 = (p1 + 1) % 26 if will_mid
      p2 = (p2 + 1) % 26 if p1 == notch1
      p0 = (p0 + 1) % 26
      [p2,p1,p0]
    end
    def enc_letter(ch, rot, ref, p, rings, plugs)
      swap = ->(x){ plugs[x] || x }
      idx = ->(x){ x.ord - 65 }
      chr = ->(i){ (65 + (i % 26)).chr }
      c = swap.call(ch)
      2.downto(0) do |i|
        wiring = ROTORS[rot[i]][:wiring]
        r = rings[i]; pos = p[i]
        si = (idx.call(c) + pos - r) % 26
        wired = wiring[si]
        so = (idx.call(wired) - pos + r) % 26
        c = chr.call(so)
      end
      c = REFLECTORS[ref][idx.call(c)]
      0.upto(2) do |i|
        wiring = ROTORS[rot[i]][:wiring]
        r = rings[i]; pos = p[i]
        si = (idx.call(c) + pos - r) % 26
        wired_index = wiring.index(chr.call(si))
        so = (wired_index - pos + r) % 26
        c = chr.call(so)
      end
      swap.call(c)
    end
  end
end
