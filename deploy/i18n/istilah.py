"""Menyesuaikan istilah Canvas berbahasa Indonesia untuk SMK Negeri 1 Banyudono.

Terjemahan Indonesia bawaan Canvas memakai istilah kampus dan terjemahan
harfiah ("Kursus", "ID SIS", "Durasi Akademis", "Cetak Biru"). Skrip ini
mengganti istilah itu dengan istilah sekolah ("Mapel", "ID Data Sekolah",
"Semester", "Mapel Induk") tanpa menyunting berkas terjemahan bawaan:

  config/locales/id.yml            dibaca saja (bawaan Canvas)
  config/locales/id_smk.yml        DITULIS: hanya kalimat yang berubah. Rails
                                   memuatnya sesudah id.yml, jadi isinya
                                   menimpa kalimat bawaan.
  packages/translations/lib/**/id.json
                                   disunting di tempat (sistem terjemahan
                                   React yang lebih baru tidak punya mekanisme
                                   timpa). Aman dijalankan berulang.

Jalankan dari akar repo, lalu bangun ulang image (bash deploy/build.sh):

  python deploy/i18n/istilah.py            # tulis berkas
  python deploy/i18n/istilah.py --laporan  # hanya tampilkan contoh perubahan

Butuh PyYAML (pip install pyyaml).
"""

import json
import random
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SOURCE_YML = ROOT / "config/locales/id.yml"
OVERLAY_YML = ROOT / "config/locales/id_smk.yml"
JSON_FILES = [
    ROOT / "packages/translations/lib/id.json",
    ROOT / "packages/translations/lib/canvas-lms/id.json",
    ROOT / "packages/translations/lib/canvas-rce/id.json",
    ROOT / "packages/translations/lib/canvas-media/id.json",
]

# Urutan penting: frasa panjang lebih dulu, baru kata tunggal.
# Setiap hasil penggantian tidak cocok lagi dengan aturan mana pun, sehingga
# menjalankan skrip berulang kali memberi hasil yang sama.
RULES = [
    # Blueprint course: mapel yang isinya disalin ke mapel lain.
    (r"\b[Kk]ursus Cetak Biru\b", "Mapel Induk"),
    (r"\bKursus cetak biru\b", "Mapel induk"),
    (r"\bkursus cetak biru\b", "mapel induk"),
    (r"\bCetak Biru\b", "Mapel Induk"),
    (r"\b[Cc]etak biru\b", "mapel induk"),
    # Course.
    (r"\bMata Kuliah\b", "Mapel"),
    (r"\bMata kuliah\b", "Mapel"),
    (r"\bmata kuliah\b", "mapel"),
    (r"\bKURSUS\b", "MAPEL"),
    (r"\bKursus\b", "Mapel"),
    (r"\bkursus\b", "mapel"),
    # SIS = Student Information System: data induk sekolah (NIS, NIP, kode mapel).
    (r"\bID SIS\b", "ID Data Sekolah"),
    (r"\bSIS ID\b", "ID Data Sekolah"),
    (r"\bData SIS\b", "Data Sekolah"),
    (r"\bdata SIS\b", "data sekolah"),
    (r"\bSIS\b", "Data Sekolah"),
    # Term.
    (r"\bDurasi Akademis\b", "Semester"),
    (r"\bDurasi akademis\b", "Semester"),
    (r"\bdurasi akademis\b", "semester"),
    # Gradebook.
    (r"\bGradebook\b", "Buku Nilai"),
    (r"\bgradebook\b", "buku nilai"),
    # Peer review: istilah Kurikulum sekolah adalah "penilaian antarteman".
    (r"\bTinjauan Sejawat\b", "Penilaian Antarteman"),
    (r"\bTinjauan sejawat\b", "Penilaian antarteman"),
    (r"\btinjauan sejawat\b", "penilaian antarteman"),
    (r"\bPeninjau Sejawat\b", "Penilai Antarteman"),
    (r"\b[Pp]eninjau sejawat\b", "penilai antarteman"),
    # Outcomes. "Capaian" bentrok dengan Capaian Pembelajaran (CP) Kurikulum
    # Merdeka, padahal di Canvas artinya daftar kompetensi yang diukur.
    (r"\b[Cc]apaian pembelajaran\b", "kompetensi"),
    (r"\bCapaian\b", "Kompetensi"),
    (r"\bcapaian\b", "kompetensi"),
    # Question banks.
    (r"\bKumpulan Pertanyaan\b", "Bank Soal"),
    (r"\b[Kk]umpulan pertanyaan\b", "bank soal"),
    (r"\bBank Pertanyaan\b", "Bank Soal"),
    (r"\bbank pertanyaan\b", "bank soal"),
    # Activity stream.
    (r"\bStream Aktivitas\b", "Aktivitas"),
    (r"\bStream\b", "Aktivitas"),
    # Conclude (course/enrollment).
    (r"\bPerampungan\b", "Pengakhiran"),
    (r"\bperampungan\b", "pengakhiran"),
    (r"\bRampungkan\b", "Akhiri"),
    (r"\brampungkan\b", "akhiri"),
    (r"\bDirampungkan\b", "Diakhiri"),
    (r"\bdirampungkan\b", "diakhiri"),
    (r"\bMerampungkan\b", "Mengakhiri"),
    (r"\bmerampungkan\b", "mengakhiri"),
    (r"\bRampung\b", "Berakhir"),
    (r"\brampung\b", "berakhir"),
    # Submission and attempts.
    (r"\bUpaya Penyerahan\b", "Kesempatan Mengumpulkan"),
    (r"\bUpaya Diizinkan\b", "Jumlah Kesempatan"),
    (r"\bUpaya\b", "Percobaan"),
    (r"\bupaya\b", "percobaan"),
    (r"\bPenyerahan\b", "Pengumpulan"),
    (r"\bpenyerahan\b", "pengumpulan"),
    (r"\bSerahkan\b", "Kumpulkan"),
    (r"\bserahkan\b", "kumpulkan"),
    (r"\bMenyerahkan\b", "Mengumpulkan"),
    (r"\bmenyerahkan\b", "mengumpulkan"),
    (r"\bDiserahkan\b", "Dikumpulkan"),
    (r"\bdiserahkan\b", "dikumpulkan"),
    # Teaching assistant.
    (r"\bTA\b", "Asisten Guru"),
    # Sisa bahasa Inggris.
    (r"\bDasboard\b", "Dasbor"),
    (r"\bDashboard\b", "Dasbor"),
    (r"\bdashboard\b", "dasbor"),
    (r"\bDefault\b", "Bawaan"),
    (r"\bdefault\b", "bawaan"),
    (r"\bOverwrite\b", "Timpa"),
    (r"\boverwrite\b", "timpa"),
    (r"\bmeng-override\b", "menimpa"),
    (r"\bApp\b", "Aplikasi"),
    # Perapian hasil: "Penilaian Tinjauan Sejawat" -> jangan "Penilaian Penilaian".
    (r"\b([Pp])enilaian Penilaian Antarteman\b", r"\1enilaian dalam Penilaian Antarteman"),
    (r"\b([Pp])enilaian penilaian antarteman\b", r"\1enilaian dalam penilaian antarteman"),
]
RULES = [(re.compile(pattern), replacement) for pattern, replacement in RULES]

# Kalimat utuh yang terjemahannya salah arti, bukan sekadar istilah.
EXACT_KEYS = {
    "published_courses_count_e7e82f3b": "Mapel Terbit (%{count})",
    "concluded_courses_94782e21": "Mapel yang Sudah Berakhir",
    "concluded_63150003": "berakhir",
    "help_4c4968b1": "Bantuan",
}
EXACT_VALUES = {
    "Bantu": "Bantuan",
}
LOGIN_BUTTON_KEY = re.compile(r"^log_in")

# Bagian yang tidak boleh disentuh: variabel (%{x}, {{x}}, {x}), tag HTML, URL.
PROTECTED = re.compile(r"%\{[^}]*\}|\{\{[^}]*\}\}|\{[^}\s]*\}|<[^>]*>|https?://\S+")


def convert_text(text):
    out = []
    pos = 0
    for match in PROTECTED.finditer(text):
        out.append(apply_rules(text[pos:match.start()]))
        out.append(match.group(0))
        pos = match.end()
    out.append(apply_rules(text[pos:]))
    return "".join(out)


def apply_rules(text):
    for pattern, replacement in RULES:
        text = pattern.sub(replacement, text)
    return text


def convert_value(key, value):
    if key in EXACT_KEYS:
        return EXACT_KEYS[key]
    if value in EXACT_VALUES:
        return EXACT_VALUES[value]
    if value == "Login" and LOGIN_BUTTON_KEY.match(str(key)):
        return "Masuk"
    return convert_text(value)


# Bagian id.yml yang berisi pengaturan, bukan teks tampilan. Mis.
# number.format.round_mode bernilai "default" dan harus tetap "default";
# menggantinya membuat setiap angka berpecahan gagal ditampilkan.
CONFIG_SCOPES = {"number", "date", "time", "datetime", "support", "i18n"}


def changed_leaves(node, key=None, depth=0):
    """Mengembalikan pohon yang hanya berisi daun yang berubah (atau None)."""
    if isinstance(node, dict):
        result = {}
        for k, v in node.items():
            if depth == 0 and k in CONFIG_SCOPES:
                continue
            sub = changed_leaves(v, k, depth + 1)
            if sub is not None:
                result[k] = sub
        return result or None
    if isinstance(node, list):
        converted = [convert_value(key, v) if isinstance(v, str) else v for v in node]
        return converted if converted != node else None
    if isinstance(node, str):
        new = convert_value(key, node)
        return new if new != node else None
    return None


JSON_STRING = re.compile(r'"(?:[^"\\]|\\.)*"(\s*:)?')


def convert_json_text(raw):
    """Mengganti nilai teks di JSON mentah; kunci dan format asli tidak diubah."""

    def replace(match):
        if match.group(1):  # kunci objek
            return match.group(0)
        old = json.loads(match.group(0))
        new = convert_value(None, old)
        return match.group(0) if new == old else json.dumps(new, ensure_ascii=False)

    return JSON_STRING.sub(replace, raw)


def collect_pairs(original, overlay, path="", pairs=None):
    pairs = [] if pairs is None else pairs
    if isinstance(overlay, dict):
        for k, v in overlay.items():
            collect_pairs(original[k], v, f"{path}.{k}", pairs)
    else:
        pairs.append((path, original, overlay))
    return pairs


class QuotedDumper(yaml.SafeDumper):
    pass


QuotedDumper.add_representer(
    str, lambda dumper, data: dumper.represent_scalar("tag:yaml.org,2002:str", data, style='"')
)


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    report_only = "--laporan" in sys.argv

    # BaseLoader membaca semua nilai sebagai teks (tanpa menebak yes/no/angka).
    source = yaml.load(SOURCE_YML.read_text(encoding="utf-8"), Loader=yaml.BaseLoader)
    overlay = changed_leaves(source["id"]) or {}
    pairs = collect_pairs(source["id"], overlay)

    print(f"{len(pairs)} kalimat berubah dari {SOURCE_YML.name}")
    random.seed(7)
    for path, before, after in random.sample(pairs, min(25, len(pairs))):
        print(f"- {path}\n    {before}\n  → {after}")
    if report_only:
        return

    header = (
        "# DIBUAT OTOMATIS oleh deploy/i18n/istilah.py dari id.yml. Jangan disunting:\n"
        "# ubah aturannya di skrip itu lalu jalankan lagi.\n"
        "# Istilah sekolah untuk LMS SMK Negeri 1 Banyudono; dimuat sesudah id.yml\n"
        "# sehingga kalimat di sini menimpa terjemahan bawaan Canvas.\n"
    )
    body = yaml.dump(
        {"id": overlay}, Dumper=QuotedDumper, allow_unicode=True, width=10_000, sort_keys=False
    )
    OVERLAY_YML.write_text(header + body, encoding="utf-8", newline="\n")
    print(f"ditulis: {OVERLAY_YML.relative_to(ROOT)}")

    for path in JSON_FILES:
        if not path.exists():
            continue
        raw = path.read_text(encoding="utf-8")
        new = convert_json_text(raw)
        if new != raw:
            json.loads(new)  # pastikan tetap JSON yang sah
            path.write_text(new, encoding="utf-8", newline="")
            print(f"diperbarui: {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
