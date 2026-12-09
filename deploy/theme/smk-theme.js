// LMS SMK Negeri 1 Banyudono - loaded through the account's custom JavaScript.
//  1. Replaces the vendor name in the browser tab title with the school's name.
//  2. Adds a welcome line and a link to the guide on the login page. (Canvas'
//     own login message setting only works behind an experimental Site Admin
//     feature.)
//  3. Puts a small "?" next to confusing terms (course menu, form labels, table
//     headers). Hovering, focusing or clicking it explains the term and links
//     to the full glossary.
//
// The glossary below is also what /custom/panduan.html renders, so a term is
// explained in one place only. Each entry:
//   id      anchor on the guide page (/custom/panduan.html#id)
//   term    the name shown in the LMS now
//   was     the name Canvas showed before deploy/i18n/istilah.py renamed it
//   aka     other names people may have heard (English, older versions)
//   cat     group on the guide page (see CATEGORIES)
//   short   one or two sentences, shown in the "?" bubble
//   more    optional extra explanation, shown on the guide page only
//   nav     course/account menu links (class names) that get a "?"
//   labels  exact label texts (lower case, without ":" or "*") that get a "?"
//   starts  label texts that start with one of these get a "?"
(function () {
  var school = "SMK Negeri 1 Banyudono";
  var guideUrl = "/custom/panduan.html";

  var CATEGORIES = [
    { id: "menu", title: "Menu di dalam mapel" },
    { id: "tugas", title: "Tugas dan penilaian" },
    { id: "orang", title: "Orang, peran, dan akun" },
    { id: "admin", title: "Pengaturan dan admin" },
    { id: "umum", title: "Istilah umum" }
  ];

  var GLOSSARY = [
    // Menu di dalam mapel
    { id: "beranda", term: "Beranda", aka: ["Home"], cat: "menu", nav: ["home"],
      short: "Halaman depan mapel, yang pertama dilihat siswa saat membuka mapel. Isinya diatur lewat “Pilih Halaman Awal”." },
    { id: "pengumuman", term: "Pengumuman", aka: ["Announcements"], cat: "menu", nav: ["announcements"],
      short: "Kabar untuk seluruh kelas. Tampil di mapel dan dikirim sebagai notifikasi ke siswa." },
    { id: "tugas", term: "Tugas", aka: ["Assignments"], cat: "menu", nav: ["assignments"],
      short: "Pekerjaan yang dikumpulkan siswa lalu dinilai guru: unggah berkas, ketik teks, kirim tautan, atau dikerjakan di kertas." },
    { id: "diskusi", term: "Diskusi", aka: ["Discussions"], cat: "menu", nav: ["discussions"],
      short: "Forum tanya jawab. Guru membuka topik, siswa membalas. Diskusi juga bisa dinilai." },
    { id: "nilai", term: "Nilai (Buku Nilai)", was: "Gradebook", aka: ["Grades", "Gradebook"], cat: "menu",
      nav: ["grades"], labels: ["gradebook", "buku nilai"],
      short: "Bagi guru: tabel nilai semua siswa untuk semua tugas, nilai akhir dihitung otomatis dari bobot. Bagi siswa: nilai dan komentar guru untuk dirinya sendiri." },
    { id: "orang", term: "Orang", aka: ["People"], cat: "menu", nav: ["people", "users"],
      short: "Daftar anggota mapel (guru dan siswa) beserta perannya. Dari sini guru menambah atau mengeluarkan siswa." },
    { id: "halaman", term: "Halaman", aka: ["Pages"], cat: "menu", nav: ["pages"],
      short: "Lembar materi yang ditulis langsung di LMS. Bisa berisi teks, gambar, video, dan tautan." },
    { id: "file", term: "File", aka: ["Files", "Berkas"], cat: "menu", nav: ["files"],
      short: "Tempat menyimpan dokumen mapel (PDF, Word, gambar) untuk dibuka atau diunduh siswa." },
    { id: "silabus", term: "Silabus", aka: ["Syllabus"], cat: "menu", nav: ["syllabus"],
      short: "Ringkasan mapel, ditambah daftar tugas dan tenggatnya yang tersusun otomatis." },
    { id: "kompetensi", term: "Kompetensi", was: "Capaian", aka: ["Capaian", "Outcomes"], cat: "menu",
      nav: ["outcomes"], labels: ["capaian", "kompetensi"],
      short: "Daftar kemampuan yang ingin diukur, mis. “Mengonfigurasi router”. Bisa ditautkan ke rubrik untuk melihat penguasaan tiap siswa.",
      more: "Dulu bernama “Capaian”. Ini bukan Capaian Pembelajaran (CP) Kurikulum Merdeka: CP dan TP cukup ditulis di halaman Beranda mapel. Menu ini boleh tidak dipakai." },
    { id: "rubrik", term: "Rubrik", aka: ["Rubrics"], cat: "menu", nav: ["rubrics"], labels: ["rubrik"],
      short: "Tabel kriteria penilaian beserta skor tiap tingkat, mis. Sangat Baik = 4, Baik = 3. Dipasang ke tugas supaya penilaian adil dan konsisten." },
    { id: "kuis", term: "Kuis", aka: ["Quizzes"], cat: "menu", nav: ["quizzes"],
      short: "Soal yang dikerjakan di LMS: pilihan ganda, isian, atau esai, bisa dengan batas waktu. Pilihan ganda dinilai otomatis." },
    { id: "modul", term: "Modul", aka: ["Modules"], cat: "menu", nav: ["modules"],
      short: "Susunan bab atau pertemuan. Satu modul mengurutkan halaman, file, tugas, dan kuis, mis. “Bab 1: Dasar Jaringan”. Siswa mengikutinya dari atas ke bawah." },
    { id: "pengaturan", term: "Pengaturan", aka: ["Settings"], cat: "menu", nav: ["settings"],
      short: "Pengaturan mapel atau akun: nama, tanggal, menu yang tampil, dan pilihan lain. Di mapel, hanya guru dan admin yang melihatnya." },

    // Tugas dan penilaian
    { id: "grup-tugas", term: "Grup Tugas", aka: ["Assignment Group", "Kelompok tugas"], cat: "tugas", labels: ["grup tugas"],
      short: "Kelompok tugas yang menentukan bobot nilai akhir, mis. Asesmen Formatif 20%, Praktik 30%. Masukkan setiap tugas ke grup yang sesuai.",
      more: "Mapel baru dari template jurusan sudah berisi grup dan bobotnya. Bobot diatur di menu Tugas, tombol titik tiga, “Bobot Grup Tugas”." },
    { id: "poin", term: "Poin", aka: ["Points"], cat: "tugas", labels: ["poin"],
      short: "Nilai maksimal sebuah tugas, mis. 100. Persentase yang diraih siswa yang dipakai untuk nilai akhir." },
    { id: "tampilkan-nilai-sebagai", term: "Tampilkan Nilai sebagai", aka: ["Display Grade as"], cat: "tugas",
      labels: ["tampilkan nilai sebagai"],
      short: "Bentuk nilai yang dilihat siswa: poin, persen, predikat (Sangat Baik, Baik, …), atau lulus/tidak lulus." },
    { id: "nilai-final", term: "Jangan perhitungkan untuk nilai final", aka: ["Do not count towards final grade"], cat: "tugas",
      starts: ["jangan perhitungkan tugas ini"],
      short: "Bila dicentang, tugas tetap dinilai tetapi tidak ikut dihitung ke nilai akhir. Cocok untuk latihan." },
    { id: "jenis-pengumpulan", term: "Jenis Pengumpulan", was: "Jenis Penyerahan", aka: ["Submission Type"], cat: "tugas",
      labels: ["jenis penyerahan", "jenis pengumpulan"],
      short: "Cara siswa mengumpulkan: Online (lewat LMS), Di atas kertas (dinilai manual), Tidak ada pengumpulan, atau lewat alat eksternal." },
    { id: "opsi-entri-online", term: "Opsi Entri Online", aka: ["Online Entry Options"], cat: "tugas",
      labels: ["opsi entri online"],
      short: "Bentuk kiriman online yang diizinkan: Entri Teks (mengetik langsung), URL Situs Web (tautan), Anotasi Siswa, dan Unggahan File." },
    { id: "anotasi-siswa", term: "Anotasi Siswa", aka: ["Student Annotation"], cat: "tugas", labels: ["anotasi siswa"],
      short: "Guru menyiapkan satu dokumen, siswa mencoret, menandai, dan memberi catatan langsung di dokumen itu lalu mengumpulkannya." },
    { id: "kesempatan", term: "Kesempatan Mengumpulkan", was: "Upaya Penyerahan", aka: ["Upaya Diizinkan", "Attempts"], cat: "tugas",
      labels: ["upaya penyerahan", "upaya diizinkan", "kesempatan mengumpulkan", "jumlah kesempatan"],
      short: "Berapa kali siswa boleh mengumpulkan. “Tanpa batas” berarti boleh mengirim ulang berkali-kali; yang dinilai kiriman terakhir." },
    { id: "tugas-grup", term: "Tugas Grup", aka: ["Group Assignment"], cat: "tugas", labels: ["tugas grup"],
      short: "Tugas yang dikerjakan berkelompok. Satu anggota mengumpulkan untuk seluruh kelompok, dan nilainya bisa diberikan ke semua anggota." },
    { id: "penilaian-antarteman", term: "Penilaian Antarteman", was: "Tinjauan Sejawat", aka: ["Peer Review"], cat: "tugas",
      labels: ["tinjauan sejawat", "penilaian antarteman"],
      short: "Siswa saling memeriksa dan mengomentari pekerjaan teman, biasanya memakai rubrik. Nilai tetap diberikan guru." },
    { id: "tetapkan-kepada", term: "Tetapkan Kepada", aka: ["Tetapkan Akses", "Assign To"], cat: "tugas",
      labels: ["tetapkan akses", "tetapkan kepada"],
      short: "Untuk siapa tugas berlaku: Semua Orang, bagian (rombel) tertentu, atau siswa tertentu. Masing-masing boleh punya tanggal sendiri." },
    { id: "batas-waktu", term: "Batas Waktu", aka: ["Due", "Tenggat"], cat: "tugas", labels: ["batas waktu"],
      short: "Tenggat pengumpulan. Kiriman sesudahnya tetap diterima tetapi ditandai Terlambat, kecuali tugas sudah ditutup lewat “Hingga”." },
    { id: "tersedia", term: "Tersedia dari / Hingga", aka: ["Available from", "Until"], cat: "tugas",
      labels: ["tersedia dari", "hingga"],
      short: "Rentang waktu tugas bisa dibuka. Sebelum “Tersedia dari” dan sesudah “Hingga”, tugas terkunci dan tidak bisa dikumpulkan. Boleh dikosongkan." },
    { id: "speedgrader", term: "SpeedGrader", aka: [], cat: "tugas",
      short: "Layar penilaian: membuka kiriman siswa satu per satu untuk memberi nilai, komentar, dan skor rubrik tanpa berpindah halaman." },
    { id: "terlambat-hilang", term: "Terlambat dan Hilang", aka: ["Late", "Missing"], cat: "tugas",
      short: "Terlambat: dikumpulkan sesudah batas waktu. Hilang: batas waktu sudah lewat dan belum ada kiriman." },
    { id: "skema-penilaian", term: "Skema Penilaian", aka: ["Grading Scheme", "Skala nilai", "Penilaian"], cat: "tugas",
      nav: ["grading_standards"], labels: ["skema penilaian"],
      short: "Aturan mengubah angka menjadi predikat, mis. 90 ke atas = Sangat Baik. Sekolah ini memakai predikat Kurikulum Merdeka." },
    { id: "bank-soal", term: "Bank Soal", was: "Kumpulan Pertanyaan", aka: ["Question Banks"], cat: "tugas",
      nav: ["question_banks"], labels: ["kumpulan pertanyaan", "bank soal"],
      short: "Simpanan soal yang bisa dipakai ulang di banyak kuis, termasuk untuk mengacak soal tiap siswa." },
    { id: "jalur-penguasaan", term: "Jalur Penguasaan", aka: ["Mastery Paths"], cat: "tugas", labels: ["jalur penguasaan"],
      short: "Materi lanjutan dibuka otomatis sesuai nilai siswa, mis. materi remedial bila nilai di bawah 70. Fitur lanjutan; boleh dibiarkan mati." },
    { id: "course-pacing", term: "Course Pacing", aka: ["Laju belajar"], cat: "tugas", labels: ["course pacing"],
      short: "Fitur untuk membagi tenggat otomatis sesuai kecepatan belajar tiap siswa. Fitur lanjutan; boleh dibiarkan mati." },

    // Orang, peran, dan akun
    { id: "akun", term: "Akun", aka: ["Account"], cat: "orang",
      short: "Punya dua arti. Di menu paling kiri, “Akun” adalah profil Anda sendiri: foto, password, notifikasi. Di menu Admin, akun berarti sekolah secara keseluruhan." },
    { id: "guru", term: "Guru", aka: ["Teacher", "Instruktur"], cat: "orang",
      short: "Pengampu mapel: menyusun materi, menilai, dan mengelola siswa di mapel tempat ia didaftarkan." },
    { id: "asisten-guru", term: "Asisten Guru", was: "TA", aka: ["TA", "Teaching Assistant", "Asisten Pengajar"], cat: "orang",
      labels: ["ta", "asisten guru"],
      short: "Guru pendamping. Hampir sama dengan Guru: bisa menilai dan mengelola isi mapel." },
    { id: "desainer", term: "Desainer", aka: ["Designer"], cat: "orang", labels: ["desainer"],
      short: "Penyusun materi: boleh mengubah isi mapel, tetapi tidak bisa melihat atau memberi nilai." },
    { id: "pengamat", term: "Pengamat", aka: ["Observer"], cat: "orang", labels: ["pengamat"],
      short: "Biasanya orang tua atau wali. Hanya bisa melihat mapel dan nilai siswa yang dikaitkan dengannya; tidak bisa mengubah apa pun." },
    { id: "siswa", term: "Siswa", aka: ["Student"], cat: "orang",
      short: "Peserta mapel: membaca materi, mengumpulkan tugas, dan melihat nilainya sendiri." },
    { id: "bagian", term: "Bagian (rombel)", aka: ["Section", "Bagian"], cat: "orang", labels: ["bagian"],
      short: "Kelompok siswa di dalam satu mapel, mis. X TKJ 1 dan X TKJ 2. Berguna bila satu mapel diikuti beberapa kelas dengan tenggat berbeda.",
      more: "Canvas menyebutnya “Bagian”. Setiap mapel punya minimal satu bagian; bila hanya satu kelas, tidak perlu diatur." },
    { id: "id-login", term: "ID Login", aka: ["Login ID", "Username"], cat: "orang", labels: ["id login"],
      short: "Nama pengguna untuk masuk ke LMS: NIS untuk siswa, NIP atau email untuk guru." },
    { id: "id-data-sekolah", term: "ID Data Sekolah", was: "ID SIS", aka: ["ID SIS", "SIS ID"], cat: "orang",
      starts: ["id sis", "id data sekolah"],
      short: "Nomor dari data induk sekolah: NIS untuk siswa, NIP untuk guru, atau kode untuk mapel. Terisi otomatis bila data dimasukkan lewat impor CSV. Boleh kosong.",
      more: "SIS singkatan dari Student Information System, yaitu sistem data siswa sekolah. Canvas memakai nomor ini untuk mencocokkan data saat admin mengimpor atau memperbarui banyak akun sekaligus. Guru dan siswa tidak perlu mengisinya." },
    { id: "pendaftaran", term: "Pendaftaran", aka: ["Enrollment"], cat: "orang",
      short: "Catatan bahwa seseorang terdaftar di sebuah mapel dengan peran tertentu, mis. siswa di mapel Dasar-dasar TKJ." },
    { id: "lihat-sebagai-siswa", term: "Lihat sebagai Siswa", aka: ["Student View"], cat: "orang",
      short: "Membuka mapel persis seperti yang dilihat siswa, memakai akun “Siswa Uji” buatan sistem. Cara terbaik memeriksa sebelum menerbitkan." },
    { id: "bertindak-sebagai", term: "Bertindak sebagai", aka: ["Act as", "Masquerade"], cat: "orang",
      short: "Admin masuk sementara sebagai pengguna lain untuk membantu memeriksa masalah. Semua tindakan tercatat." },

    // Pengaturan dan admin
    { id: "sub-akun", term: "Sub-Akun", aka: ["Sub-account"], cat: "admin", nav: ["sub_accounts"], labels: ["sub-akun"],
      short: "Kelompok di bawah akun sekolah. Di LMS ini setiap jurusan (TKJ, AK, OTKP, AKL, BDP) adalah satu sub-akun dengan template mapelnya sendiri." },
    { id: "semester", term: "Semester", was: "Durasi Akademis", aka: ["Durasi Akademis", "Term"], cat: "admin",
      nav: ["terms"], labels: ["durasi akademis", "semester"],
      short: "Periode berlakunya mapel, mis. Semester Ganjil 2026/2027. Menentukan kapan siswa bisa membuka mapel." },
    { id: "mapel-induk", term: "Mapel Induk", was: "Kursus Cetak Biru", aka: ["Cetak Biru", "Blueprint"], cat: "admin",
      labels: ["kursus cetak biru", "mapel induk"], starts: ["tampilkan kursus cetak biru", "tampilkan mapel induk"],
      short: "Mapel sumber yang isinya disalin ke beberapa mapel lain dan ikut diperbarui saat diubah. Belum dipakai di LMS ini; template jurusan bekerja dengan cara lain." },
    { id: "template-mapel", term: "Templat Mapel", aka: ["Templat Kursus", "Course Template"], cat: "admin",
      labels: ["templat kursus", "templat mapel"],
      short: "Kerangka awal yang otomatis disalin ke mapel baru di jurusan yang sama: modul, bobot nilai, rubrik, dan predikat. Setelah disalin, mapel bebas diubah." },
    { id: "kode-mapel", term: "Kode Mapel", was: "Kode Kursus", aka: ["Course Code"], cat: "admin",
      labels: ["kode kursus", "kode mapel"],
      short: "Nama singkat mapel yang tampil di kartu dasbor dan di bagian atas halaman, mis. TKJ-X-1." },
    { id: "visibilitas", term: "Visibilitas", aka: ["Visibility"], cat: "admin", labels: ["visibilitas"],
      short: "Siapa yang boleh melihat isi mapel: hanya anggota mapel (disarankan), semua pengguna LMS, atau publik." },
    { id: "partisipasi", term: "Partisipasi", aka: ["Participation"], cat: "admin", labels: ["partisipasi"],
      short: "Kapan siswa bisa mengikuti mapel: mengikuti tanggal semester, atau tanggal mulai dan berakhir khusus mapel ini." },
    { id: "impor-data-sekolah", term: "Impor Data Sekolah", was: "Impor SIS", aka: ["SIS Import"], cat: "admin",
      nav: ["sis_import"], labels: ["impor sis", "impor data sekolah"],
      short: "Admin mengunggah berkas CSV berisi banyak akun, mapel, atau pendaftaran sekaligus.",
      more: "Jangan mencentang “pembaruan batch penuh”: pilihan itu menghapus data yang tidak ada di berkas. Langkahnya ada di bagian Mulai di sini, Admin." },
    { id: "izin", term: "Izin", aka: ["Permissions"], cat: "admin", nav: ["permissions"],
      short: "Daftar apa saja yang boleh dilakukan setiap peran (guru, siswa, dan lainnya). Jangan diubah tanpa alasan kuat." },
    { id: "aplikasi", term: "Aplikasi", was: "App", aka: ["App", "Apps", "LTI", "Alat eksternal"], cat: "admin",
      nav: ["apps"], labels: ["app", "aplikasi"],
      short: "Alat tambahan dari luar yang dipasang ke LMS, mis. Google Drive atau Zoom. Hanya admin yang memasangnya." },
    { id: "opsi-fitur", term: "Opsi Fitur", aka: ["Feature Options"], cat: "admin", labels: ["opsi fitur"],
      short: "Fitur baru Canvas yang bisa dinyalakan atau dimatikan. Biarkan seperti bawaannya kecuali tahu kegunaannya." },
    { id: "kuota", term: "Kuota", aka: ["Quotas"], cat: "admin", labels: ["kuota"],
      short: "Batas ruang penyimpanan berkas untuk tiap mapel, pengguna, dan grup." },
    { id: "kunci-pengembang", term: "Kunci Pengembang", aka: ["Developer Keys", "API"], cat: "admin", nav: ["developer_keys"],
      short: "Pengaturan teknis untuk menyambungkan aplikasi luar lewat API. Hanya untuk pengelola server; jangan diubah." },
    { id: "autentikasi", term: "Autentikasi", aka: ["Authentication"], cat: "admin", nav: ["authentication"],
      short: "Cara pengguna masuk ke LMS (saat ini: ID login dan password). Salah mengubahnya bisa membuat semua orang tidak bisa masuk." },
    { id: "tema", term: "Tema", aka: ["Themes"], cat: "admin", nav: ["brand_configs"],
      short: "Warna dan tampilan LMS. Tema sekolah dipasang oleh pengelola server; perubahan di sini bisa menimpanya." },
    { id: "alat-admin", term: "Alat Admin", aka: ["Admin Tools"], cat: "admin", nav: ["admin_tools"],
      short: "Memulihkan mapel atau isi yang terhapus, dan melihat riwayat login serta perubahan nilai." },
    { id: "statistik", term: "Statistik", aka: ["Statistics", "Analytics"], cat: "admin", nav: ["statistics"],
      short: "Ringkasan angka: jumlah mapel, pengguna, dan aktivitas di LMS." },
    { id: "moderasi-eportofolio", term: "Moderasi ePortofolio", aka: ["ePortfolio Moderation"], cat: "admin",
      nav: ["eportfolio_moderation"],
      short: "Memeriksa ePortofolio (halaman karya siswa) yang ditandai sebagai spam. Jarang dipakai." },

    // Istilah umum
    { id: "mapel", term: "Mapel", was: "Kursus", aka: ["Kursus", "Course", "Mata kuliah"], cat: "umum",
      nav: ["courses"], labels: ["kursus", "mapel"],
      short: "Satu mata pelajaran untuk satu kelas di LMS. Di dalamnya ada materi, tugas, nilai, dan daftar siswa.",
      more: "Canvas aslinya menyebut ini “kursus”. Di LMS sekolah ini sebutannya diganti menjadi mapel." },
    { id: "dasbor", term: "Dasbor", was: "Dasboard", aka: ["Dashboard"], cat: "umum",
      short: "Halaman pertama setelah masuk. Berisi kartu semua mapel Anda; klik kartu untuk membuka mapel." },
    { id: "terbitkan", term: "Terbitkan", aka: ["Publish", "Diterbitkan", "Tidak Diterbitkan"], cat: "umum",
      labels: ["status kursus", "status mapel"],
      short: "Siswa hanya bisa melihat mapel, modul, tugas, atau halaman yang sudah diterbitkan. Ikon hijau berarti terbit; ikon abu-abu bergaris berarti belum." },
    { id: "akhiri-mapel", term: "Akhiri Mapel", was: "Rampungkan Kursus", aka: ["Conclude Course"], cat: "umum",
      starts: ["rampungkan kursus", "akhiri mapel"],
      short: "Menutup mapel di akhir semester. Isi dan nilai tetap tersimpan, tetapi siswa tidak bisa lagi mengumpulkan atau mengubah apa pun." },
    { id: "aktivitas-mapel", term: "Aktivitas Mapel", was: "Stream Kursus", aka: ["Stream", "Course Stream"], cat: "umum",
      starts: ["lihat stream", "lihat aktivitas"],
      short: "Daftar kejadian terbaru di mapel: pengumuman, diskusi, dan tugas yang baru dibuat." },
    { id: "pilih-halaman-awal", term: "Pilih Halaman Awal", aka: ["Choose Home Page"], cat: "umum",
      starts: ["pilih halaman awal"],
      short: "Menentukan isi Beranda mapel: halaman tulisan, daftar modul, silabus, atau aktivitas mapel." },
    { id: "daftar-periksa", term: "Daftar Periksa Penyiapan Mapel", aka: ["Course Setup Checklist"], cat: "umum",
      starts: ["daftar periksa penyiapan"],
      short: "Daftar langkah yang disarankan Canvas saat menyiapkan mapel baru. Boleh diabaikan." },
    { id: "impor-konten", term: "Impor Konten", aka: ["Import Course Content", "Salin mapel"], cat: "umum",
      starts: ["impor konten"],
      short: "Menyalin isi dari mapel lain (mis. mapel tahun lalu) atau dari berkas ekspor ke mapel ini." },
    { id: "ekspor-konten", term: "Ekspor Konten", aka: ["Export Course Content"], cat: "umum", starts: ["ekspor konten"],
      short: "Mengunduh isi mapel menjadi satu berkas, untuk cadangan atau dipindahkan ke mapel lain." },
    { id: "validasi-tautan", term: "Validasi Tautan", aka: ["Validate Links"], cat: "umum", starts: ["validasi tautan"],
      short: "Memeriksa apakah ada tautan atau gambar yang rusak di dalam isi mapel." },
    { id: "kotak-masuk", term: "Kotak Masuk", aka: ["Inbox", "Percakapan"], cat: "umum",
      short: "Pesan pribadi antara guru dan siswa, mirip email tetapi hanya di dalam LMS." },
    { id: "kalender", term: "Kalender", aka: ["Calendar"], cat: "umum",
      short: "Menampilkan tenggat tugas dan acara dari semua mapel dalam satu tampilan." },
    { id: "notifikasi", term: "Notifikasi", aka: ["Notifications"], cat: "umum",
      short: "Pemberitahuan lewat email saat ada tugas, nilai, atau pengumuman baru. Atur sendiri di Akun, lalu Notifikasi." }
  ];

  window.SMK_LMS = { school: school, guideUrl: guideUrl, categories: CATEGORIES, glossary: GLOSSARY };

  function fixTitle() {
    var suffix = /\s*\|\s*Instructure\s*$/;
    if (suffix.test(document.title)) {
      document.title = document.title.replace(suffix, " | " + school);
    }
  }

  function addLoginWelcome() {
    if (!document.body || !document.body.classList.contains("ic-Login-Body")) return;
    if (document.querySelector(".smk-login-welcome")) return;
    var header = document.querySelector(".ic-Login-header");
    if (!header) return;
    var line = document.createElement("p");
    line.className = "smk-login-welcome";
    line.textContent = "Selamat datang di LMS " + school;
    var guide = document.createElement("a");
    guide.className = "smk-login-guide";
    guide.href = guideUrl;
    guide.textContent = "Baru pertama kali? Baca panduan dan kamus istilah";
    header.insertAdjacentElement("afterend", line);
    line.insertAdjacentElement("afterend", guide);
  }

  // ---- "?" help icons ------------------------------------------------------

  var byNav = {};
  var byLabel = {};
  var byStart = [];
  GLOSSARY.forEach(function (entry) {
    (entry.nav || []).forEach(function (cls) { byNav[cls] = entry; });
    (entry.labels || []).forEach(function (text) { byLabel[text] = entry; });
    (entry.starts || []).forEach(function (text) { byStart.push([text, entry]); });
  });

  var LABEL_SELECTOR = [
    "label", "legend", "th", "dt", "h2", "h3",
    "[role='columnheader']", "[role='tab']", ".form-column-left",
    "#right-side a", "#right-side button"
  ].join(",");
  var SKIP_CLASS = /screenreader|screenReaderContent|smk-help/i;
  var SKIP_TAG = /^(SVG|SELECT|OPTION|TEXTAREA|SCRIPT|STYLE|INPUT)$/i;

  // Visible text of an element, plus the last text node that carries it (the
  // icon goes right after that text, not after an input inside the label).
  function readLabel(el) {
    var text = "";
    var last = null;
    (function walk(node) {
      for (var child = node.firstChild; child; child = child.nextSibling) {
        if (child.nodeType === 3) {
          text += child.nodeValue;
          if (/\S/.test(child.nodeValue)) last = child;
        } else if (child.nodeType === 1 && !SKIP_TAG.test(child.tagName) &&
                   !SKIP_CLASS.test(typeof child.className === "string" ? child.className : "")) {
          walk(child);
        }
      }
    })(el);
    return { text: text.replace(/\s+/g, " ").replace(/[\s:*]+$/, "").trim().toLowerCase(), last: last };
  }

  // Where to put the icon: after the label text, but outside any button or
  // link inside the label (a sortable table header, for example).
  function iconSpot(el, textNode) {
    var after = textNode;
    for (var node = textNode.parentNode; node && node !== el; node = node.parentNode) {
      if (node.tagName === "BUTTON" || node.tagName === "A" || node.getAttribute("role") === "button") after = node;
    }
    return after;
  }

  function entryForText(text) {
    if (!text || text.length > 60) return null;
    if (byLabel[text]) return byLabel[text];
    for (var i = 0; i < byStart.length; i++) {
      if (text.indexOf(byStart[i][0]) === 0) return byStart[i][1];
    }
    return null;
  }

  var bubble, bubbleOwner, hideTimer, showTimer, pinned = false;

  function buildBubble() {
    bubble = document.createElement("div");
    bubble.id = "smk-help-bubble";
    bubble.className = "smk-help-bubble";
    bubble.hidden = true;
    bubble.addEventListener("mouseenter", function () { clearTimeout(hideTimer); });
    bubble.addEventListener("mouseleave", function () { if (!pinned) scheduleHide(); });
    bubble.addEventListener("focusout", function (event) {
      if (!pinned && !bubble.contains(event.relatedTarget) && event.relatedTarget !== bubbleOwner) scheduleHide();
    });
    document.body.appendChild(bubble);
  }

  function fillBubble(entry) {
    bubble.textContent = "";
    var title = document.createElement("p");
    title.className = "smk-help-bubble__term";
    title.textContent = entry.term;
    bubble.appendChild(title);
    if (entry.was) {
      var was = document.createElement("p");
      was.className = "smk-help-bubble__was";
      was.textContent = "Dulu: " + entry.was;
      bubble.appendChild(was);
    }
    var body = document.createElement("p");
    body.className = "smk-help-bubble__text";
    body.textContent = entry.short;
    bubble.appendChild(body);
    var more = document.createElement("a");
    more.className = "smk-help-bubble__more";
    more.href = guideUrl + "#" + entry.id;
    more.target = "_blank";
    more.rel = "noopener";
    more.textContent = "Baca selengkapnya di Kamus Istilah";
    bubble.appendChild(more);
  }

  function placeBubble(icon) {
    var rect = icon.getBoundingClientRect();
    var width = bubble.offsetWidth;
    var height = bubble.offsetHeight;
    var left = Math.min(Math.max(8, rect.left - 12), window.innerWidth - width - 8);
    var top = rect.bottom + 8;
    if (top + height > window.innerHeight - 8 && rect.top - height - 8 > 8) top = rect.top - height - 8;
    bubble.style.left = left + "px";
    bubble.style.top = top + "px";
  }

  function showBubble(icon, entry, pin) {
    clearTimeout(hideTimer);
    if (!bubble) buildBubble();
    if (bubbleOwner && bubbleOwner !== icon) bubbleOwner.setAttribute("aria-expanded", "false");
    bubbleOwner = icon;
    pinned = !!pin;
    fillBubble(entry);
    bubble.hidden = false;
    placeBubble(icon);
    icon.setAttribute("aria-expanded", "true");
  }

  function hideBubble() {
    clearTimeout(showTimer);
    clearTimeout(hideTimer);
    if (!bubble || bubble.hidden) return;
    bubble.hidden = true;
    pinned = false;
    if (bubbleOwner) bubbleOwner.setAttribute("aria-expanded", "false");
    bubbleOwner = null;
  }

  function scheduleHide() {
    clearTimeout(hideTimer);
    hideTimer = setTimeout(hideBubble, 250);
  }

  function makeIcon(entry, extraClass, focusable) {
    var icon = document.createElement(focusable ? "button" : "span");
    if (focusable) icon.type = "button";
    icon.className = "smk-help" + (extraClass ? " " + extraClass : "");
    icon.setAttribute("data-term", entry.id);
    if (focusable) {
      icon.setAttribute("aria-label", "Apa itu " + entry.term + "?");
      icon.setAttribute("aria-expanded", "false");
      icon.setAttribute("aria-controls", "smk-help-bubble");
    } else {
      // Inside a link: keep "?" out of the link's spoken name.
      icon.setAttribute("aria-hidden", "true");
    }
    icon.textContent = "?";
    icon.addEventListener("mouseenter", function () {
      clearTimeout(hideTimer);
      clearTimeout(showTimer);
      if (!pinned) showTimer = setTimeout(function () { showBubble(icon, entry, false); }, 120);
    });
    icon.addEventListener("mouseleave", function () {
      clearTimeout(showTimer);
      if (!pinned) scheduleHide();
    });
    icon.addEventListener("focus", function () { showBubble(icon, entry, false); });
    icon.addEventListener("blur", function (event) {
      if (!pinned && !(bubble && bubble.contains(event.relatedTarget))) scheduleHide();
    });
    icon.addEventListener("click", function (event) {
      // Never let the click reach the label, tab or link the icon sits in.
      event.preventDefault();
      event.stopPropagation();
      clearTimeout(showTimer);
      if (pinned && bubbleOwner === icon) hideBubble();
      else showBubble(icon, entry, true);
    });
    icon.addEventListener("keydown", function (event) {
      if (event.key === "Enter" || event.key === " ") event.stopPropagation();
    });
    return icon;
  }

  function onPage(entry) {
    return document.querySelector(".smk-help[data-term='" + entry.id + "']:not(.smk-help--nav)");
  }

  function addNavIcons() {
    var links = document.querySelectorAll("#section-tabs li > a");
    for (var i = 0; i < links.length; i++) {
      var link = links[i];
      var item = link.parentNode;
      if (item.querySelector(".smk-help")) continue;
      var entry = null;
      for (var j = 0; j < link.classList.length && !entry; j++) entry = byNav[link.classList[j]] || null;
      if (!entry) continue;
      item.classList.add("smk-has-help");
      item.appendChild(makeIcon(entry, "smk-help--nav", true));
    }
  }

  function addLabelIcons() {
    var nodes = document.querySelectorAll(LABEL_SELECTOR);
    for (var i = 0; i < nodes.length; i++) {
      var el = nodes[i];
      if (el.hasAttribute("data-smk-checked") || el.closest("#section-tabs, .smk-help-bubble, .ic-app-nav-toggle-and-crumbs")) continue;
      el.setAttribute("data-smk-checked", "");
      var label = readLabel(el);
      var entry = entryForText(label.text);
      if (!entry || !label.last || onPage(entry) || el.querySelector(".smk-help")) continue;
      // Inside a link a real button would be nested interactive content, so
      // there the icon is mouse/touch only; the guide covers keyboard users.
      var inLink = el.tagName === "A";
      var spot = iconSpot(el, label.last);
      spot.parentNode.insertBefore(makeIcon(entry, inLink ? "smk-help--in-link" : "", !inLink), spot.nextSibling);
    }
  }

  // The "page not found" artwork text has no Indonesian entry in Canvas' own
  // JavaScript translations, so it stays English without this.
  var NOT_FOUND_TEXT = {
    "Whoops... Looks like nothing is here!": "Ups... Sepertinya tidak ada apa-apa di sini!",
    "We couldn't find that page!": "Halaman yang Anda cari tidak ditemukan."
  };
  function translateNotFound() {
    var root = document.getElementById("not_found_root");
    if (!root) return;
    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    for (var node = walker.nextNode(); node; node = walker.nextNode()) {
      var text = node.nodeValue.trim();
      if (NOT_FOUND_TEXT[text]) node.nodeValue = node.nodeValue.replace(text, NOT_FOUND_TEXT[text]);
    }
  }

  var scanQueued = false;
  function scan() {
    scanQueued = false;
    addNavIcons();
    addLabelIcons();
    translateNotFound();
  }
  function queueScan() {
    if (scanQueued) return;
    scanQueued = true;
    setTimeout(scan, 300);
  }

  function startHelpIcons() {
    // Only on Canvas pages (the guide page loads this file for its data).
    if (!window.ENV || !document.body || document.body.classList.contains("ic-Login-Body")) return;
    if (window.__smkHelpStarted) return;
    window.__smkHelpStarted = true;
    scan();
    // React pages render late and re-render often; keep icons in step.
    new MutationObserver(function (mutations) {
      for (var i = 0; i < mutations.length; i++) {
        var target = mutations[i].target;
        if (bubble && (target === bubble || bubble.contains(target))) continue;
        if (mutations[i].addedNodes.length) { queueScan(); return; }
      }
    }).observe(document.body, { childList: true, subtree: true });
    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && bubble && !bubble.hidden) {
        var owner = bubbleOwner;
        hideBubble();
        if (owner && owner.focus) owner.focus();
      }
    });
    document.addEventListener("click", function (event) {
      if (pinned && bubble && !bubble.contains(event.target)) hideBubble();
    });
    window.addEventListener("scroll", function () { if (!pinned) hideBubble(); else if (bubbleOwner) placeBubble(bubbleOwner); }, true);
    window.addEventListener("resize", hideBubble);
  }

  function run() {
    fixTitle();
    addLoginWelcome();
    startHelpIcons();
  }

  run();
  document.addEventListener("DOMContentLoaded", run);
})();
