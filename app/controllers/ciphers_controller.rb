require "base64"

class CiphersController < ApplicationController
  include ActionController::MimeResponds

  def index
  end

  def create
    cipher  = params[:cipher].to_s
    mode    = params[:mode] == "encrypt" ? :encrypt : :decrypt
    input_t = params[:input_type].presence || "text"

    result =
      if input_t == "file"
        build_file_payload(cipher, mode)
      else
        build_text_payload(cipher, mode)
      end

    respond_success(result.merge(cipher: cipher, mode: mode))
  rescue => e
    respond_error(e.message)
  end

  private

  def build_text_payload(cipher, mode)
    text = params[:text].to_s
    key  = params[:key].to_s
    result_str = nil
    result_bytes = nil

    case cipher
    when "vigenere"
      result_str = mode == :encrypt ? Vigenere.encrypt(text, key) : Vigenere.decrypt(text, key)
    when "autokey"
      result_str = mode == :encrypt ? Autokey.encrypt(text, key) : Autokey.decrypt(text, key)
    when "extended"
      input_bytes = text.encode("UTF-8").bytes
      result_bytes = ExtendedVigenere.process(input_bytes, key, mode)
      result_str = result_bytes.pack("C*")
    when "playfair"
      result_str = Playfair.process(text, key, mode)
    when "affine"
      a = (params[:affine_a] || 5).to_i
      b = (params[:affine_b] || 8).to_i
      result_str = mode == :encrypt ? Affine.encrypt(text, a, b) : Affine.decrypt(text, a, b)
    when "hill"
      matrix = params[:hill_key] || "6,24,1;13,16,10;20,17,15"
      result_str = Hill.process(text, matrix, mode)
    when "super"
      body_bytes = text.encode("UTF-8").bytes
      result_bytes = SuperEncryption.process(body_bytes, key, mode)
      result_str = result_bytes.pack("C*")
    when "enigma"
      settings = {
        rotors: [params[:rotor_l] || "I", params[:rotor_m] || "II", params[:rotor_r] || "III"],
        reflector: params[:reflector] || "B",
        rings: [params[:ring_l].to_i, params[:ring_m].to_i, params[:ring_r].to_i],
        positions: [params[:pos_l].to_i, params[:pos_m].to_i, params[:pos_r].to_i],
        plugs: params[:plugboard].to_s.upcase.scan(/[A-Z]{2}/).map { |p| [p[0], p[1]] }
      }
      result_str = Enigma.process(text, settings)
    else
      raise "Cipher tidak dikenali"
    end

    bytes = result_bytes || result_str.encode("UTF-8").bytes

    {
      message_bytes: bytes,
      download_bytes: bytes,
      download_filename: default_filename(cipher, mode),
      download_mime: text_based_cipher?(cipher) ? "text/plain" : "application/octet-stream",
      preview_text: preview_string(result_str),
      metadata: {}
    }
  end

  def build_file_payload(cipher, mode)
    unless %w[extended super].include?(cipher)
      raise "Untuk input file, gunakan Extended Vigenere atau Super."
    end

    file = params[:payload]
    raise "Belum ada file" unless file

    key   = params[:key].to_s
    bytes = file.read.force_encoding("BINARY").bytes

    processed =
      case cipher
      when "extended"
        ExtendedVigenere.process(bytes, key, mode)
      when "super"
        SuperEncryption.process(bytes, key, mode)
      else
        bytes
      end

    if mode == :encrypt
      packaged = CryptoUtil.pack_with_header(file.original_filename, file.content_type, processed)
      {
        message_bytes: processed,
        download_bytes: packaged,
        download_filename: "#{File.basename(file.original_filename.to_s, '.*')}_cipher.dat",
        download_mime: "application/octet-stream",
        preview_text: nil,
        metadata: {
          original_name: File.basename(file.original_filename.to_s),
          original_type: file.content_type
        }
      }
    else
      raw_name, raw_mime, payload = CryptoUtil.unpack_header(processed)
      filename = raw_name.present? ? File.basename(raw_name) : "plain.out"
      mime = raw_mime.presence || "application/octet-stream"
      {
        message_bytes: payload,
        download_bytes: payload,
        download_filename: filename,
        download_mime: mime,
        preview_text: preview_string(payload.pack("C*")),
        metadata: {
          original_name: filename,
          original_type: raw_mime
        }
      }
    end
  end

  def respond_success(payload)
    message_bytes = payload.fetch(:message_bytes)
    download_bytes = payload.fetch(:download_bytes)
    download_data = download_bytes.pack("C*")
    download_href = "data:#{payload[:download_mime] || 'application/octet-stream'};base64,#{Base64.strict_encode64(download_data)}"

    locals = payload.merge(
      base64: CryptoUtil.base64(message_bytes),
      download_href: download_href,
      download_size: download_data.bytesize
    )

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update("result", partial: "ciphers/result", locals: locals) }
      format.html do
        @result = locals
        render :index, status: :ok
      end
      format.json do
        render json: {
          base64: locals[:base64],
          filename: locals[:download_filename],
          size: locals[:download_size]
        }
      end
    end
  end

  def respond_error(message)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update("result", partial: "ciphers/error", locals: { message: message }) }
      format.html do
        flash.now[:alert] = message
        render :index, status: :unprocessable_entity
      end
      format.json { render json: { error: message }, status: :unprocessable_entity }
    end
  end

  def preview_string(raw)
    return "" unless raw
    sample = raw.dup
    sample.force_encoding("UTF-8")
    return sample if sample.valid_encoding?

    ascii = raw.bytes.all? { |b| b.between?(32, 126) || [9, 10, 13].include?(b) }
    ascii ? raw.encode("UTF-8", invalid: :replace, undef: :replace) : ""
  end

  def default_filename(cipher, mode)
    base = "#{cipher}_#{mode == :encrypt ? 'cipher' : 'plain'}"
    ext = text_based_cipher?(cipher) ? "txt" : "dat"
    "#{base}.#{ext}"
  end

  def text_based_cipher?(cipher)
    %w[vigenere autokey playfair affine hill enigma].include?(cipher)
  end
end
