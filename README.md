# Kripto App

Web based cryptography playground built with Ruby on Rails. The UI lets you try several classical ciphers, encrypt or decrypt either raw text or arbitrary files, and download the result. All outputs are shown in Base64 (lowercase, no spaces) to satisfy the course requirements.

## Features

- **Classical substitution & transposition ciphers**
  - Vigenere (standar 26 huruf)
  - Auto-Key Vigenere
  - Extended Vigenere (256 byte)
  - Playfair (5x5, J digabung dengan I)
  - Affine (huruf alfabet, validasi koprima)
  - Hill (matriks 2x2 / 3x3, lengkap dengan invers modulo)
- **Super Encryption**: Extended Vigenere dilanjutkan Columnar Transposition.
- **Enigma simulator**: pilih rotor, reflector, ring setting, posisi awal, dan plugboard.
- **Input fleksibel**: teks langsung atau unggah file biner (khusus Extended Vigenere & Super).
- **Output Base64**: hasil selalu ditampilkan dalam Base64 lowercase tanpa spasi dan bisa diunduh sebagai file biner.

## Prerequisites

- Ruby 3.2 (lihat `.ruby-version`)
- Bundler (`gem install bundler`)
- Node/Yarn is not required thanks to import maps.
- Optional: Distrobox container `ubuntu-rubyonrails` seperti yang digunakan pengembang.

## Getting Started

```bash
# install dependencies
bundle install

# start the development server
bin/rails server
```

Open http://localhost:3000 in your browser.

## Usage

1. Pilih jenis cipher, mode (enkripsi/dekripsi), dan sumber input (teks atau file).
2. Masukkan kunci:
   - Cipher alfabet: huruf saja, non-alfabet akan dihapus otomatis.
   - Extended/Super: kunci bisa berupa karakter bebas (UTF-8).
   - Affine: masukkan `a` dan `b`; nilai `a` harus koprima dengan 26.
   - Hill: beri matriks `NxN` dipisah `,` dan `;`.
   - Enigma: atur rotor, ring, posisi, dan plugboard (format `"AB CD"`).
3. Teks hasil (plaintext atau ciphertext) ditampilkan sebagai Base64.
4. Gunakan tombol unduh untuk mendapatkan file biner hasil enkripsi/dekripsi.

**Catatan file upload**: Saat enkripsi file, nama & mime asal disimpan di header. Pada proses dekripsi, file kembali ke bentuk semula sehingga cukup simpan dengan nama yang disarankan.

## Project Structure

- `app/controllers/ciphers_controller.rb`  
  Mengatur permintaan, validasi input, serta format respon (Turbo/HTML/JSON).
- `app/services/*`  
  Implementasi masing-masing cipher dan utilitas kriptografi (`CryptoUtil`, `ColumnarTransposition`, dll).
- `app/views/ciphers/index.html.erb`  
  Halaman utama dengan form UI dan tampilan hasil.

Tidak ada database atau background job; seluruh logika berjalan di layer service.

## Testing

Belum ada suite otomatis. Untuk verifikasi manual:

1. Jalankan server lokal.
2. Coba setiap cipher untuk mode enkripsi → dekripsi dengan kunci yang sama.
3. Untuk file, unggah file kecil (mis. PNG), enkripsi, unduh hasil, lalu decrypt kembali dan bandingkan dengan file asli.

## Deployment

Belum ada pipeline bawaan. Aplikasi Rails standar ini bisa dijalankan dengan:

```bash
RAILS_ENV=production bundle exec rails assets:precompile
RAILS_ENV=production bundle exec rails server
```
