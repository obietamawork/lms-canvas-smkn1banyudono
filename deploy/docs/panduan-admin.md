# Panduan Admin

Untuk pengelola LMS SMK Negeri 1 Banyudono. Peran lain dijelaskan di [peran-dan-hak-akses.md](peran-dan-hak-akses.md).

## 1. Masuk dan amankan akun

1. Buka alamat LMS, masuk dengan email admin.
2. Segera ganti password awal: klik foto/nama profil di menu kiri, **Pengaturan**, ubah password. Simpan di pengelola password, jangan di berkas biasa.
3. Pakai password panjang (tiga kata acak atau lebih). Jangan dibagikan; bila perlu admin kedua, buat akun admin terpisah.

## 2. Menu admin

Klik **Admin** di menu kiri, pilih **SMK Negeri 1 Banyudono**. Menu yang sering dipakai: **Orang**, **Mapel**, **Sub-Akun**, **Tema**, **Impor Data Sekolah**, **Pengaturan**.

Struktur sekolah sudah disiapkan: lima sub-akun jurusan (Teknik Komputer dan Jaringan, Asisten Keperawatan, Otomatisasi dan Kelola Perkantoran, Akuntansi dan Keuangan Lembaga, Bisnis Daring dan Pemasaran), ditambah "Manually-Created Courses". Canvas aslinya menyebut mapel "kursus"; di LMS ini sebutannya sudah diganti menjadi mapel.

## 3. Membuat akun pengguna

Pendaftaran mandiri dimatikan: hanya admin yang membuat akun.

### Satu per satu
**Admin > Orang > tombol tambah Orang.** Isi nama lengkap, email, dan **ID login** (NIS untuk siswa, NIP atau email untuk guru).

### Banyak sekaligus (disarankan untuk siswa)
Dicoba langsung pada sistem ini: login dengan NIS dan password berhasil.

1. Buat berkas `users.csv` dengan kolom persis seperti ini:

   ```
   user_id,login_id,password,first_name,last_name,email,status
   2025001,2025001,GantiSaya-001,Budi,Santoso,budi@contoh.sch.id,active
   2025002,2025002,GantiSaya-002,Siti,Aminah,siti@contoh.sch.id,active
   ```

   - `user_id` dan `login_id`: pakai NIS. Siswa login dengan NIS ini.
   - `password`: sementara, minta siswa menggantinya setelah masuk. **Hapus berkas CSV sesudah impor** karena berisi password.
   - `email` wajib unik. Bila siswa tidak punya email, isi alamat pengganti yang unik.
2. **Admin > Impor Data Sekolah** (dulu "Impor SIS"), pilih berkas.
3. **Jangan** mencentang **"Ini adalah pembaruan batch penuh"**: opsi itu menghapus data yang tidak ada di berkas.
4. Klik **Proses Data**, tunggu status *imported*. Bila ada kesalahan, Canvas menampilkannya di halaman yang sama.

Ubah data: unggah ulang CSV dengan `user_id` yang sama. Nonaktifkan: isi `status` dengan `deleted` hanya bila akunnya memang harus dihapus.

## 4. Membuat mapel dan mendaftarkan guru

1. **Admin > Sub-Akun >** pilih jurusan **> Mapel >** tambah mapel. Memilih sub-akun jurusan membuat mapel otomatis berisi **kerangka template jurusan** (modul, bobot nilai, rubrik, skala predikat, halaman beranda). Isi sisanya adalah tugas guru.
2. Beri nama sesuai mapel, mis. "Dasar-dasar TKJ Kelas X".
3. Buka mapel, **Orang**, tambah orang, masukkan ID login guru, pilih peran **Guru**.
4. Mapel harus **diterbitkan** agar terlihat siswa: tombol **Terbitkan** di halaman beranda mapel. Guru bisa melakukannya sendiri.

Template ("Template Mapel ...") hanya bisa disunting, tidak boleh didaftari siapa pun. Untuk mengubah kerangka bagi mapel berikutnya, sunting template di sub-akun terkait; mapel yang sudah ada tidak berubah.

## 5. Mendaftarkan siswa ke mapel

Di mapel: **Orang**, tambah orang, masukkan ID login (NIS), pilih peran **Siswa**. Banyak NIS dipisah baris atau koma. Guru pengampu juga bisa melakukannya.

Siswa yang tidak lagi mengikuti mapel: di daftar Orang, pilih siswanya dan **nonaktifkan/keluarkan**; nilainya tidak ikut hilang jika dinonaktifkan.

## 6. Mengizinkan guru membuat mapel (opsional)

Bawaan: guru tidak bisa membuat mapel. Bila ingin mereka bisa, pengaturan akun "guru dapat membuat mapel" harus dinyalakan. Mapel yang dibuat guru masuk ke "Manually-Created Courses" dan mendapat **Template Mapel Umum**, bukan template jurusan. Minta bantuan pengembang untuk menyalakannya dan mengujinya; belum diaktifkan sekarang.

## 7. Bantuan sehari-hari

| Situasi | Tindakan |
|---|---|
| Siswa lupa password | **Admin > Orang >** cari akun **> Edit**, atur password baru. Pemulihan lewat email baru berfungsi bila pengiriman email (SMTP) sudah disambungkan dan diuji; sampai saat itu admin yang mereset. |
| Salah ketik nama | Admin > Orang > Edit |
| Melihat apa yang dilihat siswa | Di mapel: **Lihat sebagai Siswa**, atau **Admin > Orang >** akun **> Bertindak sebagai** (dicatat oleh sistem). |
| Guru ganti | Daftarkan guru baru sebagai Guru, lalu nonaktifkan guru lama. |

## 8. Hal yang diurus di server

Dikerjakan pengelola server, bukan lewat menu ini. Rinciannya di [../README.md](../README.md): backup harian, pemulihan, pembaruan, dan uji beban.

- Pastikan backup berjalan dan **salinannya ada di luar server**.
- Jangan membuka layanan lain ke internet selain situs https.
- Periksa kesehatan data sesudah pembaruan: `bash seed.sh identity verify`, `smk_templates verify`, `theme verify`.
