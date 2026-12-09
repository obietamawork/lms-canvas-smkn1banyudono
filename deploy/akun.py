#!/usr/bin/env python3
"""Gives every row of data/akun.csv a password and writes the credential sheet.

    python akun.py                                    # address taken from .env
    python akun.py --alamat https://lms.contoh.sch.id

Rows that already have a password keep it: running this again only fills in
new rows and rewrites data/kredensial-akun.md. Both files hold personal data
and passwords and stay out of git (see .gitignore). The accounts themselves
are created by `bash seed.sh akun apply`, which reads the same CSV.
"""

import argparse
import csv
import datetime
import os
import re
import secrets
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CSV_PATH = HERE / "data" / "akun.csv"
SHEET_PATH = HERE / "data" / "kredensial-akun.md"
COLUMNS = ["peran", "login", "nama", "nis", "nisn", "jk", "kata_sandi"]
ROLES = ["admin", "guru", "siswa"]
LOGIN = re.compile(r"^[a-z0-9._-]+$")
# Same alphabet as seed/latihan.rb: no 0/o or 1/l/i, which are easy to misread.
PASSWORD_CHARS = "abcdefghjkmnpqrstuvwxyz23456789"
MONTHS = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli",
          "Agustus", "September", "Oktober", "November", "Desember"]


def new_password():
    return "-".join("".join(secrets.choice(PASSWORD_CHARS) for _ in range(4)) for _ in range(3))


def display_name(name):
    """School rosters are in capitals; Canvas shows them as typed. Must match
    display_name in seed/akun.rb."""
    name = " ".join(name.split())
    return " ".join(w[:1].upper() + w[1:].lower() for w in name.split()) if name.isupper() else name


def site_address():
    values = {}
    env = HERE / ".env"
    if env.exists():
        for line in env.read_text(encoding="utf-8").splitlines():
            key, sep, value = line.partition("=")
            if sep:
                values[key.strip()] = value.strip().strip("'\"")
    if not values.get("CANVAS_DOMAIN"):
        return None
    scheme = "http" if values.get("CANVAS_SSL") == "false" else "https"
    return f"{scheme}://{values['CANVAS_DOMAIN']}"


def read_rows():
    # Excel with Indonesian settings saves CSV with ";" and a byte order mark.
    text = CSV_PATH.read_text(encoding="utf-8-sig")
    first = text.splitlines()[0] if text else ""
    delimiter = ";" if first.count(";") > first.count(",") else ","
    reader = csv.DictReader(text.splitlines(), delimiter=delimiter)
    absent = [c for c in COLUMNS if c not in (reader.fieldnames or [])]
    if absent:
        sys.exit(f"{CSV_PATH}: kolom tidak ada: {', '.join(absent)}")
    return [{c: (row.get(c) or "").strip() for c in COLUMNS} for row in reader]


def check(rows):
    errors = []
    seen = {}
    for line, row in enumerate(rows, start=2):
        row["login"] = row["login"].lower()
        if row["peran"] not in ROLES:
            errors.append(f"baris {line}: peran harus salah satu dari {', '.join(ROLES)}")
        if not LOGIN.match(row["login"]):
            errors.append(f"baris {line}: login hanya boleh huruf kecil, angka, titik, - atau _")
        if not row["nama"]:
            errors.append(f"baris {line}: nama kosong")
        if row["peran"] == "siswa":
            if not row["nisn"].isdigit():
                errors.append(f"baris {line}: NISN harus angka")
            # Excel drops leading zeros; NISN always has 10 digits.
            row["nisn"] = row["nisn"].zfill(10)
        for column in ("login", "nisn"):
            value = row[column]
            if value and (column, value) in seen:
                errors.append(f"baris {line}: {column} {value} sudah dipakai di baris {seen[(column, value)]}")
            seen.setdefault((column, value), line)
    if errors:
        sys.exit("\n".join(errors))


def write_csv(rows):
    with open(CSV_PATH, "w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=COLUMNS, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def write_sheet(rows, address):
    today = datetime.date.today()
    out = [
        "# Akun LMS SMK Negeri 1 Banyudono",
        "",
        f"Alamat: **{address}**  ",
        f"Dibuat: {today.day} {MONTHS[today.month - 1]} {today.year}",
        "",
        "> Berisi kata sandi dan data pribadi siswa. Jangan diunggah ke GitHub, grup WhatsApp,",
        "> atau tempat umum lain. Berikan kepada tiap orang hanya baris miliknya.",
        "",
        "## Cara masuk",
        "",
        "1. Buka alamat di atas.",
        "2. Isi **nama pengguna** dan **kata sandi** dari tabel. Semuanya huruf kecil; tanda hubung ikut diketik.",
        "3. Setelah masuk, ganti kata sandi: **Akun → Pengaturan → Edit Pengaturan → Ubah Kata Sandi**.",
        "",
        "Lupa kata sandi? Admin dapat menggantinya di **Admin → Orang → (nama) → Edit** pada bagian login.",
        "",
    ]
    for role, title in (("admin", "Admin"), ("guru", "Guru")):
        members = [r for r in rows if r["peran"] == role]
        if members:
            out += [f"## {title}", "", "| Nama | Nama pengguna | Kata sandi |", "|---|---|---|"]
            out += [f"| {display_name(r['nama'])} | `{r['login']}` | `{r['kata_sandi']}` |" for r in members]
            out.append("")
    students = [r for r in rows if r["peran"] == "siswa"]
    if students:
        out += [f"## Siswa ({len(students)} orang)", "",
                "| No | NIS | Nama | Nama pengguna | Kata sandi |", "|---:|---|---|---|---|"]
        out += [f"| {i} | {r['nis']} | {display_name(r['nama'])} | `{r['login']}` | `{r['kata_sandi']}` |"
                for i, r in enumerate(students, start=1)]
        out.append("")
    SHEET_PATH.write_text("\n".join(out), encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--alamat", help="alamat LMS yang dicetak di lembar kredensial")
    args = parser.parse_args()

    rows = read_rows()
    check(rows)
    added = 0
    for row in rows:
        if not row["kata_sandi"]:
            row["kata_sandi"] = new_password()
            added += 1
    write_csv(rows)
    address = args.alamat or site_address() or "(alamat LMS)"
    write_sheet(rows, address)
    for path in (CSV_PATH, SHEET_PATH):
        os.chmod(path, 0o600)

    counts = ", ".join(f"{sum(r['peran'] == role for r in rows)} {role}" for role in ROLES)
    print(f"{len(rows)} akun ({counts}); kata sandi baru: {added}")
    print(f"lembar kredensial: {SHEET_PATH}")


if __name__ == "__main__":
    main()
