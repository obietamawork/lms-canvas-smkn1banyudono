# LMS SMK Negeri 1 Banyudono: panduan operasional

Canvas LMS dalam mode production (Docker). Semua perintah dijalankan dari folder `deploy/`.

## Isi folder

| Berkas | Fungsi |
|---|---|
| `build.sh` | membangun image (`all`, `base` lambat ±15 menit, `final` hitungan detik) |
| `gen-env.sh` | membuat `.env` berisi rahasia acak (sekali saja) |
| `setup.sh` | pengisian awal: skema database dan akun admin |
| `seed.sh` | menjalankan skrip di `seed/` (`identity`, `smk_templates`, `theme`, `akun`, `latihan`), mode `apply` atau `verify` |
| `akun.py`, `data/` | daftar akun sekolah dan pembuat kata sandi (isi `data/` tidak ikut git, lihat "Akun sekolah") |
| `backup.sh`, `restore.sh` | backup dan pemulihan |
| `loadtest/run.sh` | uji beban 40 siswa sintetis (jangan di server berisi data asli) |
| `theme/` | CSS dan JS tema sekolah (logo Canvas tidak diubah), ikon "?" penjelas istilah, dan halaman `panduan.html` |
| `i18n/istilah.py` | mengganti istilah Canvas dengan istilah sekolah (Kursus → Mapel, ID SIS → ID Data Sekolah, dst.) |
| `docs/` | panduan pengguna: admin, guru, siswa, dan tabel peran |

## Menjalankan di laptop (http://canvas.localhost:3000)

```bash
bash gen-env.sh local
bash build.sh                       # sekali; ulangi hanya bila kode berubah
CANVAS_LMS_ADMIN_EMAIL=admin@smkn1banyudono.sch.id \
CANVAS_LMS_ADMIN_PASSWORD='kata sandi panjang' bash setup.sh
for s in identity smk_templates theme; do bash seed.sh $s apply; done
```

Buka `http://canvas.localhost:3000` (bukan `localhost:3000`; editor teks memanggil balik Canvas dengan nama itu).
Email keluar masuk ke kotak mailpit di `http://localhost:8025`.

## Memasang di VPS

Kebutuhan: Linux dengan Docker + Compose, RAM minimal 4 GB (disarankan 6 GB bila 40 siswa aktif bersamaan), domain yang mengarah ke VPS, port 80 dan 443 terbuka.

```bash
git clone <repo> /opt/lms && cd /opt/lms
bash deploy/gen-env.sh https lms.contoh.sch.id
cd deploy && bash build.sh
CANVAS_LMS_ADMIN_EMAIL=... CANVAS_LMS_ADMIN_PASSWORD=... bash setup.sh
for s in identity smk_templates theme; do bash seed.sh $s apply; done
# akun siswa, guru, admin: salin data/akun.csv dulu (lihat "Akun sekolah")
bash seed.sh akun apply && bash seed.sh akun verify
```

Sertifikat https dari Let's Encrypt diurus otomatis oleh Caddy. Aktifkan backup harian:

```
0 2 * * * cd /opt/lms/deploy && bash backup.sh >> backup/backup.log 2>&1
```

Salin `deploy/backup/` ke luar server secara berkala. Backup di disk yang sama tidak selamat bila disknya rusak.

## Template mapel

Lima sub-akun jurusan masing-masing punya template. **Mapel baru yang dibuat admin di dalam sub-akun jurusan** otomatis berisi kerangka jurusan itu. Pada pengaturan sekarang guru **tidak** bisa membuat mapel sendiri (pengaturan akun bawaan Canvas mati), jadi admin membuat mapel di sub-akun jurusan. Bila pengaturan itu kelak dinyalakan, mapel buatan guru masuk ke "Manually-Created Courses" dan mendapat **Template Mapel Umum**. Setelah dibuat, mapel sepenuhnya milik guru: template tidak mengunci apa pun dan tidak ikut berubah bila template disunting.

Mengubah template: sunting mapel "Template Mapel ..." di sub-akun terkait (hanya memengaruhi mapel yang dibuat sesudahnya). Menjalankan `seed.sh smk_templates apply` lagi tidak menimpa suntingan itu.

## Akun sekolah (admin, guru, siswa)

Daftar akun ada di `data/akun.csv`, satu baris per orang: `peran` (`admin`, `guru`, atau `siswa`), `login`, `nama`, `nis`, `nisn`, `jk`, `kata_sandi`. Formatnya ada di `data/akun.contoh.csv`. Siswa masuk dengan NIS, dan NISN dicatat sebagai ID Data Sekolah. Nama yang ditulis dengan huruf kapital semua ditampilkan seperti "Ahmad Nur Huda"; nama yang ditulis dengan huruf campuran dibiarkan apa adanya.

**`data/akun.csv` dan `data/kredensial-akun.md` berisi data pribadi siswa dan kata sandi, jadi sengaja tidak ikut git** (lihat `.gitignore`). Simpan salinannya di tempat aman, bukan di GitHub atau grup obrolan.

Di laptop, dari folder `deploy/`:

```bash
python akun.py --alamat https://lms.contoh.sch.id   # isi kata sandi baris baru, tulis data/kredensial-akun.md
scp data/akun.csv pengguna@vps:/opt/lms/deploy/data/
```

Di VPS, dari `/opt/lms/deploy`:

```bash
bash seed.sh akun apply     # buat akun dan mapel "Uji Coba LMS"
bash seed.sh akun verify
```

`akun.py` hanya membuat kata sandi untuk baris yang kolom kata sandinya masih kosong; kata sandi yang sudah ada tidak diubah. `seed.sh akun apply` memasang kata sandi hanya saat akun dibuat, jadi menjalankannya ulang tidak menimpa kata sandi yang sudah diganti pemiliknya. Untuk menambah siswa atau guru: tambah baris dengan kata sandi kosong, jalankan `python akun.py`, salin lagi ke VPS, lalu `bash seed.sh akun apply`. Bila ada yang lupa kata sandi, admin menggantinya lewat **Admin → Orang**.

Mapel "Uji Coba LMS" (kode `UJI-LMS`) dibuat di akun induk dari Template Mapel Umum. Isinya satu pengumuman, dua tugas (satu memakai rubrik), satu kuis tentang cara memakai LMS, dan satu diskusi. Guru di berkas menjadi pengajarnya dan semua siswa terdaftar di dalamnya. Admin dapat mengganti nama mapel ini atau memindahkannya ke sub-akun jurusan.

## Akun latihan

Untuk mencoba LMS sebelum dipakai sungguhan:

```bash
bash seed.sh latihan apply           # buat akun latihan dan mapel latihan, cetak kata sandinya
bash seed.sh latihan_cleanup apply   # hapus semuanya lagi
```

Skrip membuat lima akun (`latihan.admin`, `latihan.guru`, `latihan.siswa1` sampai `latihan.siswa3`) dan mapel "Latihan - Komputer dan Jaringan Dasar" di sub-akun TKJ. Isinya kerangka template TKJ ditambah satu pengumuman, dua tugas, satu kuis, dan satu diskusi. Siswa 2 dan 3 sudah mengumpulkan Tugas 1, jadi guru punya bahan untuk dinilai; siswa 1 belum mengerjakan apa pun. Setiap `apply` mengganti kata sandi kelima akun dengan yang baru dan mencetaknya, tetapi tidak mengubah isi mapel yang sudah ada. Jangan dijalankan di server yang sudah dipakai siswa sungguhan; bila terpaksa, hapus dengan `latihan_cleanup` segera sesudahnya.

## Istilah, ikon "?", dan halaman panduan

Bahasa Indonesia bawaan Canvas memakai istilah kampus dan terjemahan harfiah. Tiga lapis bantuan untuk pengguna:

1. **Istilah sekolah.** `python i18n/istilah.py` (butuh Python dengan PyYAML) membaca `config/locales/id.yml` bawaan Canvas lalu menulis `config/locales/id_smk.yml`, berisi hanya kalimat yang diubah; Rails memuatnya sesudah `id.yml`, jadi berkas bawaan tidak disentuh. Skrip yang sama menyunting di tempat `packages/translations/lib/**/id.json` (aman dijalankan berulang). Aturan penggantian ada di bagian atas skrip. Perubahan istilah baru terlihat setelah `bash build.sh` (base, lama), karena terjemahan JavaScript dibuat saat build.
2. **Ikon "?"** di samping istilah yang membingungkan (menu mapel, label form, judul kolom). Isinya diambil dari kamus di `theme/smk-theme.js` (daftar `GLOSSARY`). Menambah atau mengubah istilah: sunting daftar itu, `bash build.sh final`, `docker compose up -d`, `bash seed.sh theme apply`.
3. **Halaman Panduan & Kamus Istilah** di `/custom/panduan.html`, dibuka dari menu **Bantuan** (diatur oleh `seed.sh theme apply`). Isinya langkah dasar per peran, arti ikon, dan kamus yang sama dengan ikon "?".

Setelah `git pull` yang memperbarui terjemahan Canvas, jalankan lagi `python i18n/istilah.py` sebelum `bash build.sh`.

### Berkas Canvas yang diubah di luar `deploy/`

Periksa berkas-berkas ini saat menggabungkan pembaruan Canvas:

| Berkas | Alasan |
|---|---|
| `config/locales/id_smk.yml` | dibuat oleh `i18n/istilah.py`; jangan disunting manual |
| `packages/translations/lib/**/id.json` | disunting oleh `i18n/istilah.py` |
| `app/controllers/application_controller.rb` (`render_rescue_action`) | halaman error (mis. "Halaman Tidak Ditemukan") sebelumnya selalu tampil dalam bahasa Inggris, karena bahasa pengguna sudah dilepas sebelum halaman error digambar |

## Perawatan

- Perbarui kode: `git pull`, `bash build.sh`, `docker compose up -d`, lalu `bash seed.sh theme apply`.
- Ubah tema: sunting `theme/smk-theme.css` atau `.js`, `bash build.sh final`, `docker compose up -d`, `bash seed.sh theme apply`.
- Periksa kesehatan data: `bash seed.sh identity verify`, `smk_templates verify`, `theme verify`.
- Pulihkan: uji dulu ke database sementara (`bash restore.sh backup/<waktu> canvas_uji`). Pemulihan ke produksi butuh `RESTORE_CONFIRM=yes`.

## Penyetelan

Di `.env`: `PASSENGER_MAX_POOL_SIZE` (bawaan 3, tiap proses ±0,5 GB), `CANVAS_JOB_WORKERS`, `POSTGRES_SHARED_BUFFERS`. Pada uji beban 40 siswa dengan 3 proses web, median 0,28 detik dan p95 1,6 detik; menaikkan ke 4 proses menurunkan antrean bila RAM cukup.

Jangan memakai `worker_max_memory_usage` di `config/delayed_jobs.yml`: itu batas keras yang membuat worker mati terus (sudah dialami; lihat komentar di berkas itu).
