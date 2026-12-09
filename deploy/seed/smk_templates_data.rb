# frozen_string_literal: true

# What each template contains. Only structure lives here: subjects (mapel) are
# filled in by teachers, so there is no subject content, CP or TP text.
module SmkTemplates
  # Kurikulum Merdeka reports achievement bands, not a pass mark (KKM).
  GRADING_SCHEME_TITLE = "Skala Predikat Kurikulum Merdeka"
  GRADING_SCHEME = [["Sangat Baik", 0.9], ["Baik", 0.8], ["Cukup", 0.7], ["Perlu Bimbingan", 0.0]].freeze

  RATING_LEVELS = [[4, "Sangat Baik"], [3, "Baik"], [2, "Cukup"], [1, "Perlu Bimbingan"]].freeze

  FRONT_PAGE_TITLE = "Beranda Mapel"
  FRONT_PAGE_BODY = <<~HTML
    <h2>Selamat datang di mapel ini</h2>
    <p><em>Halaman ini adalah kerangka bawaan. Guru bebas mengubah, menghapus, atau menambah apa pun.</em></p>
    <h3>Identitas Mapel</h3>
    <p>Fase / Kelas: &hellip;<br>Guru pengampu: &hellip;<br>Alokasi waktu: &hellip;</p>
    <h3>Capaian Pembelajaran (CP)</h3>
    <p>&hellip;</p>
    <h3>Tujuan Pembelajaran (TP)</h3>
    <ol><li>&hellip;</li></ol>
    <h3>Penilaian</h3>
    <p>Rincian bobot ada di menu Nilai. Predikat: Sangat Baik, Baik, Cukup, Perlu Bimbingan.</p>
  HTML

  MODULES = [
    "Informasi Mapel",
    "Capaian dan Tujuan Pembelajaran",
    "Materi Pembelajaran",
    "Asesmen Formatif"
  ].freeze

  # Each template: the modules/groups that differ from the common part, plus a
  # practical-performance rubric. Group weights always add up to 100.
  GENERAL = {
    account: nil, # root account
    course_name: "Template Mapel Umum",
    course_code: "TPL-UMUM",
    practice_module: "Praktik dan Projek",
    final_module: "Asesmen Sumatif",
    groups: [["Asesmen Formatif", 20], ["Praktik dan Projek", 40], ["Asesmen Sumatif", 40]],
    rubric_title: "Rubrik Unjuk Kerja Umum",
    criteria: ["Persiapan", "Pelaksanaan sesuai prosedur", "Hasil kerja", "Keselamatan dan kerapian", "Dokumentasi atau laporan"]
  }.freeze

  JURUSAN = [
    {
      account: "Teknik Komputer dan Jaringan",
      course_name: "Template Mapel TKJ",
      course_code: "TPL-TKJ",
      practice_module: "Praktik Laboratorium Jaringan",
      final_module: "Asesmen Sumatif dan Projek",
      groups: [["Asesmen Formatif", 20], ["Praktik Laboratorium", 30], ["Asesmen Sumatif", 30], ["Projek", 20]],
      rubric_title: "Rubrik Unjuk Kerja Praktik Jaringan",
      criteria: ["Perencanaan dan persiapan alat", "Pelaksanaan sesuai prosedur", "Hasil konfigurasi berfungsi", "Keselamatan kerja (K3) dan kerapian", "Dokumentasi dan laporan"]
    },
    {
      account: "Asisten Keperawatan",
      course_name: "Template Mapel Asisten Keperawatan",
      course_code: "TPL-AK",
      practice_module: "Praktik Keterampilan Klinis",
      final_module: "Asesmen Sumatif",
      groups: [["Asesmen Formatif", 15], ["Praktik Keterampilan", 40], ["Asesmen Sumatif", 25], ["Sikap Profesional", 20]],
      rubric_title: "Rubrik Praktik Keterampilan Klinis",
      criteria: ["Persiapan alat dan pasien", "Pelaksanaan sesuai SOP", "Komunikasi terapeutik", "Keselamatan pasien dan pencegahan infeksi", "Dokumentasi tindakan"]
    },
    {
      account: "Otomatisasi dan Kelola Perkantoran",
      course_name: "Template Mapel Otomatisasi dan Kelola Perkantoran",
      course_code: "TPL-OTKP",
      practice_module: "Praktik Administrasi Perkantoran",
      final_module: "Asesmen Sumatif dan Projek",
      groups: [["Asesmen Formatif", 20], ["Praktik Administrasi", 30], ["Asesmen Sumatif", 30], ["Projek", 20]],
      rubric_title: "Rubrik Praktik Administrasi Perkantoran",
      criteria: ["Ketepatan dan kerapian dokumen", "Ketepatan waktu", "Penggunaan aplikasi perkantoran", "Pengarsipan", "Etika dan layanan kantor"]
    },
    {
      account: "Akuntansi dan Keuangan Lembaga",
      course_name: "Template Mapel Akuntansi dan Keuangan Lembaga",
      course_code: "TPL-AKL",
      practice_module: "Praktik Akuntansi",
      final_module: "Asesmen Sumatif dan Projek",
      groups: [["Asesmen Formatif", 20], ["Praktik Akuntansi", 30], ["Asesmen Sumatif", 30], ["Projek", 20]],
      rubric_title: "Rubrik Praktik Akuntansi",
      criteria: ["Ketepatan jurnal dan posting", "Kelengkapan laporan keuangan", "Kesesuaian dengan standar akuntansi", "Ketelitian perhitungan", "Ketepatan waktu penyelesaian"]
    },
    {
      account: "Bisnis Daring dan Pemasaran",
      course_name: "Template Mapel Bisnis Daring dan Pemasaran",
      course_code: "TPL-BDP",
      practice_module: "Proyek Bisnis Daring",
      final_module: "Asesmen Sumatif dan Portofolio",
      groups: [["Asesmen Formatif", 15], ["Proyek Toko Daring", 35], ["Asesmen Sumatif", 25], ["Portofolio", 25]],
      rubric_title: "Rubrik Proyek Bisnis Daring",
      criteria: ["Perencanaan produk dan pasar", "Kualitas konten dan tampilan toko", "Strategi pemasaran digital", "Pelayanan pelanggan", "Presentasi dan portofolio"]
    }
  ].freeze

  ALL = (JURUSAN + [GENERAL]).freeze
end
