module CryptoUtil
  AZ = ("A".."Z").to_a.freeze
  def self.only_letters(s) = s.to_s.upcase.gsub(/[^A-Z]/, "")
  def self.ch2n(c) = c.ord - 65
  def self.n2ch(n) = (65 + (n % 26)).chr
  def self.mod(a,n) = (a % n + n) % n
  def self.egcd(a,b) = b==0 ? [a,1,0] : (g,x1,y1 = egcd(b, a % b); [g, y1, x1 - (a / b).floor * y1])
  def self.mod_inv(a,m)
    g,x,_y = egcd(mod(a,m), m)
    raise "Tidak ada invers modulo (koprima)" unless g == 1
    mod(x, m)
  end
  def self.base64(bytes)
    [bytes.pack('C*')].pack('m0').downcase # m0 = no newlines
  end
  # Header: KF1 | nameLen u16 | name | mimeLen u16 | mime | payload
  def self.pack_with_header(name, mime, payload)
    name_b = name.to_s.encode('UTF-8'); mime_b = (mime.presence || 'application/octet-stream').encode('UTF-8')
    out = ["KF1".b, [name_b.bytesize].pack('n'), name_b, [mime_b.bytesize].pack('n'), mime_b, payload.pack('C*')].join
    out.bytes
  end
  def self.unpack_header(bytes)
    str = bytes.pack('C*')
    return ["", "application/octet-stream", bytes] unless str.start_with?("KF1")
    i = 3
    name_len = str[i,2].unpack1('n'); i+=2
    name = str[i, name_len]; i+=name_len
    mime_len = str[i,2].unpack1('n'); i+=2
    mime = str[i, mime_len]; i+=mime_len
    payload = str[i..].bytes
    [name, mime, payload]
  end
end
