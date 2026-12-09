# Canvas LMS for SMK Negeri 1 Banyudono

A production Docker deployment of Canvas LMS, localised for an Indonesian vocational high school (SMK): school terminology, in-app explanations of confusing terms, course templates per department, and scripted accounts.

This is a deployment and localisation of [Canvas LMS](https://github.com/instructure/canvas-lms) by Instructure, not a new LMS. The code is Canvas at upstream commit [`1c9f0bb801`](https://github.com/instructure/canvas-lms/commit/1c9f0bb8013ed69c4f2efe11fd483025469b7e6c) (30 April 2026) plus the changes listed below. The upstream history is not included in this repository. Canvas's original README is kept as [README.canvas.md](README.canvas.md).

**My role:** built for a client. I did the deployment and localisation alone, from the Docker stack to the terminology, the guides and the verification scripts.
**Status:** prepared for deployment.

## Highlights

- **A production stack in one folder.** [`deploy/`](deploy/) runs Canvas with PostgreSQL, Redis, background jobs and the rich-content editor service under Docker Compose, with optional automatic HTTPS through Caddy, generated secrets, and backup and restore scripts.
- **4,530 interface strings in the language schools use.** A generator rewrites Canvas's Indonesian translation from university and literal terms to school terms (Kursus → Mapel, ID SIS → ID Data Sekolah, Gradebook → Buku Nilai). It writes an overlay file, so Canvas's own translation stays untouched and can be regenerated after an upgrade.
- **Explanations where the confusion happens.** A small "?" icon beside 76 confusing terms opens a short explanation, linked to a searchable guide and glossary page.
- **An upstream bug fixed.** Canvas error pages such as "page not found" always rendered in English, because the user's language had already been cleared when the page was drawn. They now follow the user's language.
- **Measured and checked.** A k6 load test with 40 simulated students recorded a median page time of 0.28 s and a 95th percentile of 1.6 s. The setup scripts for the school identity, course templates, theme and accounts each have a verify script that checks the result.

## Screenshots

| | |
|---|---|
| ![Login page with the school welcome message and a link to the guide](deploy/docs/screenshots/login.png) | ![A student's course page with the explanation of "Modul" open](deploy/docs/screenshots/ikon-bantuan.png) |
| Login page with the school welcome and a link to the guide for first-time users | The "?" beside a menu item explains the term in plain Indonesian |
| ![The guide and glossary page, searching for "ID SIS"](deploy/docs/screenshots/panduan.png) | ![A student's grades page with weighted groups and the band "Baik"](deploy/docs/screenshots/nilai-siswa.png) |
| The guide and glossary: searching the old term "ID SIS" finds its new name | A student's grades: weighted assessment groups and the Kurikulum Merdeka band |

The screenshots use practice accounts with fictional names.

## What I built

Compared with upstream `1c9f0bb801`, only these paths differ: [`deploy/`](deploy/), [`config/locales/id_smk.yml`](config/locales/id_smk.yml), the four `id.json` files under [`packages/translations/lib/`](packages/translations/lib/), [`app/controllers/application_controller.rb`](app/controllers/application_controller.rb#L2242-L2285), [`Gemfile`](Gemfile#L21-L23), and this README (Canvas's original moved to [README.canvas.md](README.canvas.md)).

### Production stack

| Files | What they do |
|---|---|
| [`docker-compose.yml`](deploy/docker-compose.yml) | Canvas web and job workers, PostgreSQL, Redis, the rich-content editor API and a mail catcher |
| [`docker-compose.https.yml`](deploy/docker-compose.https.yml), [`Caddyfile`](deploy/Caddyfile) | Public server mode with automatic Let's Encrypt certificates |
| [`docker-compose.local.yml`](deploy/docker-compose.local.yml) | Plain-HTTP mode bound to localhost, for trying it on a laptop |
| [`Dockerfile.base`](deploy/Dockerfile.base), [`Dockerfile`](deploy/Dockerfile), [`build.sh`](deploy/build.sh) | Two-stage image build: a slow base with compiled assets, and a final layer for configuration and theme that rebuilds in seconds |
| [`config/`](deploy/config/), [`nginx/`](deploy/nginx/) | Production configuration read from environment variables, and the web server setup |
| [`gen-env.sh`](deploy/gen-env.sh), [`setup.sh`](deploy/setup.sh) | Generates random secrets into `.env`; creates the database and the first admin |
| [`backup.sh`](deploy/backup.sh), [`restore.sh`](deploy/restore.sh) | Backs up the database, uploaded files and secrets; restores into a scratch database for testing, or into production only with `RESTORE_CONFIRM=yes` |
| [`loadtest/`](deploy/loadtest/) | k6 load test with 40 synthetic students, created and removed by the script |

### School setup scripts

The scripts in [`deploy/seed/`](deploy/seed/) run through [`seed.sh`](deploy/seed.sh) and are safe to run again. Identity, templates, theme and accounts each have a `_verify.rb` partner that checks the result.

| Script | What it sets up |
|---|---|
| [`identity.rb`](deploy/seed/identity.rb) | School name, Indonesian as the default language, Asia/Jakarta time zone |
| [`smk_templates.rb`](deploy/seed/smk_templates.rb), [`smk_templates_data.rb`](deploy/seed/smk_templates_data.rb) | A course template for each of five departments plus a general one: modules, weighted assessment groups adding up to 100, a five-criterion performance rubric, and the Kurikulum Merdeka achievement bands (Sangat Baik, Baik, Cukup, Perlu Bimbingan). New courses copy their department's template. |
| [`theme.rb`](deploy/seed/theme.rb) | School colours, the login welcome, the custom CSS and JavaScript, and the guide as the first item of the Help menu |
| [`akun.rb`](deploy/seed/akun.rb) with [`akun.py`](deploy/akun.py) | Admin, teacher and student accounts from a CSV roster (students log in with their school number), random 12-character passwords, a printable credential sheet, and one course for user testing |
| [`latihan.rb`](deploy/seed/latihan.rb), [`latihan_cleanup.rb`](deploy/seed/latihan_cleanup.rb) | Practice accounts with random passwords and a sample course with assignments, a quiz and a discussion; the cleanup script removes them |

### Terminology and in-app help

| Files | What they do |
|---|---|
| [`deploy/i18n/istilah.py`](deploy/i18n/istilah.py) | The renaming rules and the generator. It skips placeholders, HTML and URLs, and leaves Rails settings such as number formats alone. |
| [`config/locales/id_smk.yml`](config/locales/id_smk.yml) | Generated overlay with only the changed strings, loaded after Canvas's `id.yml` |
| [`packages/translations/lib/`](packages/translations/lib/) | The same renaming in the JavaScript translations (`id.json`, `canvas-lms/id.json`, `canvas-rce/id.json`, `canvas-media/id.json`) |
| [`deploy/theme/smk-theme.js`](deploy/theme/smk-theme.js), [`smk-theme.css`](deploy/theme/smk-theme.css) | The glossary, the "?" icons and their explanation bubble, and the login welcome |
| [`deploy/theme/panduan.html`](deploy/theme/panduan.html) | Guide and glossary page: first steps for teachers, students and admins, icon meanings, and every renamed term |

### Fixes in Canvas code

- [`app/controllers/application_controller.rb`](app/controllers/application_controller.rb#L2242-L2285): `render_rescue_action` now sets the user's language before drawing an error page and resets it afterwards.
- [`Gemfile`](Gemfile#L21-L23): a guard that returns early when the `bundler-multilock` plugin is not installed, and loads it explicitly when it is.

### Guides (in Indonesian)

[`deploy/README.md`](deploy/README.md) is the operations guide. [`deploy/docs/`](deploy/docs/) has guides for [admins](deploy/docs/panduan-admin.md), [teachers](deploy/docs/panduan-guru.md) and [students](deploy/docs/panduan-siswa.md), and a table of [roles and permissions](deploy/docs/peran-dan-hak-akses.md).

## How to deploy

On a Linux server with Docker Compose, at least 4 GB of RAM (6 GB for 40 students working at the same time), a domain pointing at it, and ports 80 and 443 open:

```bash
git clone <this repository> /opt/lms && cd /opt/lms
bash deploy/gen-env.sh https lms.example.sch.id
cd deploy && bash build.sh
CANVAS_LMS_ADMIN_EMAIL=... CANVAS_LMS_ADMIN_PASSWORD=... bash setup.sh
for s in identity smk_templates theme; do bash seed.sh $s apply; done
```

The full steps, including laptop mode, accounts, backups and tuning, are in [`deploy/README.md`](deploy/README.md) (in Indonesian).

## Load test

[`deploy/loadtest/`](deploy/loadtest/) creates 40 synthetic students in a course built from a department template. Each one logs in, then opens the dashboard, the course home, the modules, the grades and the course list API, pausing 1 to 3 seconds between pages. Users ramp up over 30 seconds and hold for 2 minutes, and the test fails if the 95th percentile page time exceeds 2 seconds.

Recorded result, from [`deploy/README.md`](deploy/README.md#penyetelan): with 3 web processes, a median page time of **0.28 s** and a 95th percentile of **1.6 s**.

## Student data

Student rosters and generated passwords never enter git. [`deploy/.gitignore`](deploy/.gitignore) excludes everything in `deploy/data/` except the sample [`akun.contoh.csv`](deploy/data/akun.contoh.csv), which shows the format with made-up rows.

## License

Canvas LMS is Copyright (C) 2011 Instructure, Inc. and is licensed under the GNU Affero General Public License, version 3. See [LICENSE](LICENSE) and [COPYRIGHT](COPYRIGHT). The changes in this repository are distributed under the same license.

## Author

Obietama Ilham Rafsanjani
GitHub: [obietamawork](https://github.com/obietamawork)
LinkedIn: [Obietama Ilham Rafsanjani](https://www.linkedin.com/in/obietama-ilham-rafsanjani-53bba31b8)
