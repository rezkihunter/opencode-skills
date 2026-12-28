# opencode-skills

<p align="center">
  <a href="https://github.com/rezkihunter/opencode-skills/blob/main/LICENSE"><img alt="Lisensi MIT" src="https://img.shields.io/github/license/rezkihunter/opencode-skills?style=for-the-badge"></a>
  <img alt="Platform: Termux, Linux, macOS, Windows" src="https://img.shields.io/badge/Platform-Termux_|_Linux_|_macOS_|_Windows-blue?style=for-the-badge">
  <img alt="Skills: 4" src="https://img.shields.io/badge/Skills-4_terpasang-brightgreen?style=for-the-badge">
  <img alt="OpenCode 2.x" src="https://img.shields.io/badge/OpenCode-2.x-black?style=for-the-badge">
  <a href="https://github.com/rezkihunter/opencode-skills/commits/main"><img alt="Commit terakhir" src="https://img.shields.io/github/last-commit/rezkihunter/opencode-skills?style=for-the-badge"></a>
  <a href="https://github.com/rezkihunter/opencode-skills/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/rezkihunter/opencode-skills?style=for-the-badge"></a>
</p>

**Mulai cepat (60 detik) — full setup:**

```bash
git clone https://github.com/rezkihunter/opencode-skills.git
cd opencode-skills
./setup.sh
```

Lalu buka **sesi OpenCode baru** dan coba `@ctx-doctor`. Detail lengkapnya di
[Full setup](#full-setup) di bawah.

<details open>
<summary><b>Daftar isi — klik untuk menutup / membuka</b></summary>

- [Isi repo](#isi-repo)
- [Skill yang tersedia dan apa fungsinya](#skill-yang-tersedia-dan-apa-fungsinya)
- [Syarat](#syarat)
- [Full setup: semua skill + ctx sekaligus](#full-setup)
  - [Verifikasi full setup](#verifikasi-full-setup)
  - [Copot full setup / ctx](#copot-ctx)
- [Cara pasang skill saja (tanpa plugin ctx)](#cara-pasang-skill-saja-tanpa-plugin-ctx)
- [Verifikasi berhasil](#verifikasi-berhasil)
- [Update skill](#update-skill)
- [Copot / uninstall skill](#uninstall)
- [Troubleshooting: skill tidak muncul](#troubleshooting)
- [Sumber asli](#sumber-asli)
- [Keamanan singkat](#keamanan-singkat)

</details>

Kumpulan skill OpenCode yang bisa dipasang ulang di mesin/project lain.
Skill itu file Markdown bernama `SKILL.md` berisi instruksi untuk agent —
pasang = salin folder skill ke folder skill OpenCode, tidak ada proses build.

Repo ini berisi `structured-workflow` **dan ctx fullstack**: skill
`ctx-doctor` / `ctx-stats` / `ctx-upgrade` plus panduan pasang plugin
**context-mode**-nya (plugin + MCP tool `ctx_*` + hooks). Skill ctx saja
tidak bisa jalan tanpa plugin-nya — lihat bagian
[Full setup](#full-setup).

## Isi repo

| Skill | Sumber | Ikut di repo? |
| --- | --- | --- |
| `structured-workflow` | `~/.config/opencode/skills/` (file lokal) | ✅ Ya |
| `ctx-doctor`, `ctx-stats`, `ctx-upgrade` | `~/.config/opencode/skills/` (dibuat plugin **context-mode** / ctx — sumber asli: [mksglu/context-mode](https://github.com/mksglu/context-mode)) | ✅ Ya — fullstack: skill + panduan pasang plugin/MCP-nya di bawah |
| `opencode`, `report` | **Embedded / built-in** di aplikasi OpenCode | ❌ Tidak — sudah ada tanpa perlu dipasang |

Struktur repo:

```text
opencode-skills/
├── README.md                  <- dokumen ini
├── LICENSE                    <- MIT
├── setup.sh                   <- FULL SETUP: skills + ctx plugin sekaligus
├── install.sh                 <- script pasang skills saja (Linux/macOS/Termux)
└── skills/
    ├── structured-workflow/
    │   └── SKILL.md           <- isi skill, disalin apa adanya dari aslinya
    ├── ctx-doctor/
    │   └── SKILL.md           <- stub: manggil tool ctx_doctor (butuh plugin)
    ├── ctx-stats/
    │   └── SKILL.md           <- stub: manggil tool ctx_stats (butuh plugin)
    └── ctx-upgrade/
        └── SKILL.md           <- stub: manggil tool ctx_upgrade (butuh plugin)
```

## Skill yang tersedia dan apa fungsinya

Ada dua jenis skill di repo ini: **skill instruksi** (isinya mengatur cara
agent bekerja) dan **skill pemicu ctx** (isinya menyuruh agent memanggil
tool tertentu dari plugin context-mode).

### `structured-workflow` — cara agent bekerja terstruktur dan hemat token

Skill ini mengatur bagaimana agent menyelesaikan tugas langkah demi
langkah: mengklasifikasikan tugas dulu, memilih jalur kerja termurah
(misalnya meringkas output besar dengan `ctx_execute`, meng-index file
besar sekali lalu mencarinya berulang kali dengan `ctx_search`, atau
menggabungkan perintah CLI dalam satu baris), menyusun rencana mini,
mengerjakan, memverifikasi dengan bukti nyata, lalu melapor secara
ringkas. Di dalamnya juga ada aturan kapan sinkronisasi sesi
(`ctx_resume`) dan indexing (`ctx_index`) perlu dipakai dan kapan tidak
usah.

Skill ini dimuat otomatis oleh agent untuk tugas 3+ langkah, file/output
besar (di atas 100 baris atau yang akan dicari ulang), riset, dan analisis
log/data. Kamu juga bisa memanggilnya manual dengan
`@structured-workflow`.

### `ctx-doctor` — cek kesehatan instalasi context-mode

Skill ini mengecek apakah context-mode terpasang dan bekerja dengan
benar: versi, Node.js, config dan hooks agent, koneksi MCP,
project/worktree, kesehatan database, isi index, dan timing hook.
Hasilnya ditampilkan sebagai tabel; baris yang gagal disertai
penyebabnya, cara memperbaikinya, dan tautan dokumentasi. Skill ini
menampilkan tabel tersebut apa adanya plus daftar perbaikan secara
urut.

Skill ini manual saja, tidak dimuat agent otomatis — ketik `@ctx-doctor`
saat context-mode error atau untuk memastikan instalasinya sehat.

### `ctx-stats` — lihat penghematan konteks

Skill ini menampilkan laporan penghematan konteks: seberapa banyak
konteks yang dijauhkan dari chat oleh context-mode, dirinci per tool dan
per agent lengkap dengan tabel, ditambah satu kalimat yang menyebut
penghematan terbesarnya.

Skill ini manual saja, tidak dimuat agent otomatis — ketik `@ctx-stats`
saat kamu menanyakan soal hemat/penggunaan konteks.

### `ctx-upgrade` — update context-mode

Skill ini memperbarui context-mode ke rilis terbaru untuk agent ini
(sekaligus menulis ulang entri config context-mode miliknya sendiri),
lalu menampilkan tabel perubahan beserta info apakah restart OpenCode
diperlukan. Setelahnya skill ini menjalankan cek `ctx_doctor` sebagai
verifikasi hasil update.

Skill ini manual saja, tidak dimuat agent otomatis — ketik
`@ctx-upgrade` saat kamu meminta context-mode diperbarui.

Catatan: tiga skill `ctx-*` hanya berfungsi bila plugin context-mode
terpasang — tanpa plugin, tool `ctx_*` yang mereka panggil tidak tersedia.
`structured-workflow` juga memakai tool-tool ctx di sebagian isinya, jadi
keduanya paling pas dipasang bersamaan lewat [full setup](#full-setup).

## Syarat

1. OpenCode sudah terpasang. Cek dengan:

   ```bash
   opencode --version
   ```

   Belum punya? Ikuti petunjuk di <https://opencode.ai/>, lalu ulangi cek ini.
2. `git` hanya perlu kalau mau clone repo ini. Di Termux: `pkg install git`.
   Tanpa git pun bisa: unduh ZIP repo ini lalu ekstrak di terminal.

<a id="full-setup"></a>

## Full setup — semua skill + ctx sekaligus (disarankan)

Sekali jalan, beres: skill terpasang *dan* ctx fullstack (plugin
context-mode: MCP tool `ctx_*` + hooks + skill `ctx-*`) aktif. Untuk
Linux/macOS/Termux:

```bash
git clone <URL-REPO-INI> opencode-skills   # lewati kalau sudah punya foldernya
cd opencode-skills

./setup.sh            # FULL: skill global + plugin ctx (global)
./setup.sh --project  # skill khusus folder tempat perintah dijalankan, plugin ctx tetap global
```

Alur full setup:

```mermaid
flowchart TD
    A["git clone repo ini"] --> B["./setup.sh"]
    B --> C{"opencode ada di PATH?"}
    C -- "tidak" --> C1["Pasang OpenCode dulu<br/>dari opencode.ai"]
    C -- "ya" --> D["install.sh: salin semua folder skills/<br/>versi lama dibackup ke .backups"]
    D --> E{"context-mode sudah<br/>terdaftar sbg plugin?"}
    E -- "ya" --> G["Lewati pemasangan plugin"]
    E -- "tidak" --> F["opencode plugin add context-mode"]
    F --> H{"berhasil?"}
    H -- "tidak" --> I["Fallback manual: npm i -g context-mode<br/>+ gabung config, config lama dibackup"]
    H -- "ya" --> J["Verifikasi: opencode plugin list"]
    I --> J
    G --> J
    J --> K["Buka sesi OpenCode baru<br/>coba @ctx-doctor"]
```

Yang dilakukan `setup.sh`, urut:

1. Cek `opencode` ada di PATH (kalau tidak, berhenti dengan petunjuk).
2. Pasang semua folder di `skills/` (`structured-workflow` + `ctx-*`) lewat
   `install.sh` — versi lama skill dibackup ke `.backups/` di folder tujuan.
3. Pasang ctx: kalau `opencode plugin list` sudah menunjukkan `context-mode`,
   langkah ini dilewati. Kalau belum, script menjalankan cara resmi
   OpenCode 2: `opencode plugin add context-mode`. Kalau itu gagal, script
   fallback manual: `npm i -g context-mode`, lalu menggabungkan entri plugin
   + MCP `context-mode` ke `~/.config/opencode/opencode.json` — config lama
   dibackup dulu (`opencode.json.bak-<timestamp>`), kunci config lain tidak
   disentuh. Script ini idempotent: aman dijalankan ulang kapan pun.
4. Verifikasi: `context-mode` harus muncul di `opencode plugin list`.

Butuh internet untuk unduhan pertama. Node.js/npm hanya dibutuhkan jalur
fallback manual (cek dengan `node --version`); jalur
`opencode plugin add` tidak perlu menjalankan npm secara manual.

> Pilih **salah satu** jalur ctx: `opencode plugin add` **atau** config
> manual. Jangan dua-duanya, nanti plugin-nya dobel.
> Pengguna OpenCode 1.19: perintah plugin-nya
> `opencode plugin context-mode --global` (dan cek dengan
> `opencode mcp list --pure`).

### Verifikasi full setup

1. Skill ada (global): `ls ~/.config/opencode/skills/structured-workflow/SKILL.md`
   — untuk mode `--project`, cek `.opencode/skills/structured-workflow/SKILL.md`
   dari folder project-nya.
2. Plugin ctx terdaftar: `opencode plugin list` menunjukkan baris `context-mode`.
3. **Buka sesi OpenCode baru** (wajib — sesi lama tidak membaca ulang).
4. Coba prompt `@ctx-doctor cek instalasi context-mode` (muncul tabel hasil
   cek) dan `@structured-workflow` untuk tugas multi-langkah.

<a id="copot-ctx"></a>

### Copot full setup / ctx

- Skill saja: hapus folder skill-nya, lihat bagian uninstall di bawah.
- Plugin ctx (OpenCode 2): `opencode plugin remove context-mode`, lalu
  buka sesi baru. Kalau folder `ctx-*` dipasang manual dari repo ini,
  hapus juga `~/.config/opencode/skills/ctx-doctor|ctx-stats|ctx-upgrade`.
- Jalur manual: hapus entri context-mode dari `plugins` dan
  `mcp.servers` di `opencode.json`, lalu `npm uninstall -g context-mode`.

## Cara pasang skill saja (tanpa plugin ctx)

Ada 4 cara. Pilih **satu** saja. Cara 1 paling gampang. Bagian ini hanya
menyalin folder skill; untuk ctx fullstack pakai full setup di atas.

### Cara 1 — Script otomatis (disarankan)

Untuk Linux / macOS / Termux. Script hanya menyalin folder `skills/*` ke
folder tujuan dan **membackup versi lama** ke folder hidden `.backups/`
di tujuan (nama `<skill>.<YYYYMMDD-HHMMSS>`)
kalau skill dengan nama yang sama sudah ada. Script tidak mengakses jaringan
dan tidak membaca token apa pun.

```bash
git clone <URL-REPO-INI> opencode-skills   # lewati kalau sudah punya foldernya
cd opencode-skills

./install.sh            # pasang GLOBAL: berlaku untuk semua project di mesin ini
./install.sh --project  # pasang ke PROJECT: hanya folder tempat perintah dijalankan
./install.sh --help     # lihat bantuan
```

- Mode global menyalin ke `~/.config/opencode/skills/`
  (di Termux, `~` adalah `/data/data/com.termux/files/home`).
- Mode `--project` menyalin ke `<folder-project>/.opencode/skills/`.
  Jalankan dari dalam folder project-nya, misalnya `cd ~/projectku && ~/opencode-skills/install.sh --project`.

Kalau `install.sh` ditolak jalan dengan pesan *Permission denied*, beri izin dulu:

```bash
chmod +x install.sh
```

### Cara 2 — Salin manual, global (semua project)

```bash
mkdir -p ~/.config/opencode/skills
cp -r skills/structured-workflow ~/.config/opencode/skills/
```

### Cara 3 — Salin manual, khusus satu project

Jalankan dari dalam folder project tujuan:

```bash
mkdir -p .opencode/skills
cp -r /path/ke/opencode-skills/skills/structured-workflow .opencode/skills/
```

Catatan: kalau project dan repo ini satu mesin, ganti `/path/ke/opencode-skills`
dengan lokasi repo sebenarnya, misalnya `~/opencode-skills`.

<details>
<summary><b>Cara 4 — Tanpa menyalin (lanjut / tingkat mahir) — klik untuk membuka</b></summary>

Tunjuk langsung folder `skills/` repo ini lewat config `skills` di
`opencode.json` / `opencode.jsonc`. Update skill nanti cukup `git pull`,
tidak perlu menyalin ulang.

1. Buka config global `~/.config/opencode/opencode.jsonc`
   (kalau belum ada, buat file itu).
2. Tambahkan/gabung kunci `skills` berikut — **jangan menimpa isi config lain**:

   ```jsonc
   {
     "$schema": "https://opencode.ai/config.json",
     "skills": ["~/opencode-skills/skills"]
   }
   ```

   Path yang benar: `~/...` = dari home user, path absolut dipakai apa adanya,
   path relatif dihitung dari folder kerja OpenCode (bukan dari file config),
   jadi pakai bentuk `~/...` atau absolut supaya tidak salah sasaran.
3. Sesuaikan `~/opencode-skills` dengan lokasi clone repo ini di mesinmu.

</details>

<details>
<summary><b>Pengguna Windows (PowerShell) — klik untuk membuka</b></summary>

Script `install.sh` untuk bash. Di PowerShell, pakai cara manual:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\opencode\skills"
Copy-Item -Recurse .\skills\structured-workflow "$env:USERPROFILE\.config\opencode\skills\"
```

Untuk satu project, dari dalam folder project:

```powershell
New-Item -ItemType Directory -Force .opencode\skills
Copy-Item -Recurse <path-ke-repo>\skills\structured-workflow .opencode\skills\
```

</details>

## Verifikasi berhasil

1. File ada di tujuan. Contoh global:

   ```bash
   ls ~/.config/opencode/skills/structured-workflow/SKILL.md
   ```

   Untuk plugin project, cek `.opencode/skills/structured-workflow/SKILL.md`
   dari folder project-nya.
2. **Tutup dan buka sesi OpenCode baru.** Skill dibaca saat sesi/proses mulai,
   jadi sesi lama yang masih terbuka tidak akan langsung melihat skill baru.
3. Di sesi baru, sebut skill-nya langsung, misalnya:

   ```text
   @structured-workflow bantu kerjakan tugas ini langkah demi langkah: ...
   ```

   Atau beri tugas 3+ langkah — agent akan memuat skill ini sendiri.

## Update skill

```bash
cd opencode-skills
git pull
./install.sh            # cara 1-3: jalankan ulang setelah pull
# cara 4: tidak perlu apa-apa, cukup git pull
```

<a id="uninstall"></a>

## Copot / uninstall skill

```bash
# global:
rm -rf ~/.config/opencode/skills/structured-workflow

# per-project (dari folder project):
rm -rf .opencode/skills/structured-workflow
```

Kalau pakai cara 4, hapus baris `"~/opencode-skills/skills"` dari array
`skills` di config, bukan menghapus folder skill.

<a id="troubleshooting"></a>

## Kalau skill tidak muncul / tidak termuat

<details>
<summary><b>Tabel troubleshooting — klik untuk membuka</b></summary>

| Gejala | Penyebab umum & perbaikan |
| --- | --- |
| File tidak ketemu saat `ls` | Path tujuan salah. Global harus `~/.config/opencode/skills/<nama>/SKILL.md`, project harus `.opencode/skills/<nama>/SKILL.md` dari folder project. |
| Nama file huruf kecil/diubah (`skill.md`) | Harus persis `SKILL.md` (kapital semua). OpenCode hanya mengenali file bernama itu, atau `.md` di root folder `skills/`. |
| Sudah benar tapi sesi tidak berubah | Sesi lama belum baca ulang — mulai sesi OpenCode baru (langkah verifikasi no. 2). |
| Skill termuat tapi isinya versi lain | Ada ID yang sama di beberapa tempat; yang menang = sumber dengan prioritas lebih tinggi (embedded < `.claude`/`.agents` < global OpenCode < project OpenCode < config `skills`). Hapus duplikat yang tidak dipakai, atau sengaja pakai project untuk override global. |
| Folder terlalu dalam | `SKILL.md` maksimal 6 level di bawah folder `skills/`. Pola repo ini (`skills/<nama>/SKILL.md`) aman. |
| Termux tapi skill tidak ada | Pastikan memakai path `~`, bukan path desktop Linux lain. Di Termux `~/.config/opencode/skills` sudah benar apa adanya. |

</details>

## Sumber asli

- **context-mode (ctx)** — proyek asli oleh Mert Koseoglu:
  [github.com/mksglu/context-mode](https://github.com/mksglu/context-mode)
  (paket npm `context-mode`, versi `2.2.25`). Skill `ctx-doctor` / `ctx-stats` / `ctx-upgrade`
  di folder `skills/` adalah salinan versi terpasang dari plugin tersebut —
  plugin context-mode membuatnya otomatis di
  `~/.config/opencode/skills/ctx-*/SKILL.md` saat plugin aktif. Di repo ini
  ketiganya disimpan sebagai cadangan/portable, dan hanya berfungsi bila
  plugin context-mode terpasang (lihat [Full setup](#full-setup)).
  Lisensi aslinya **Elastic License 2.0 (ELv2)** — teks lengkapnya
  disertakan di
  [third-party/context-mode-Elastic-2.0.txt](third-party/context-mode-Elastic-2.0.txt).
  Lisensi MIT milik repo ini **tidak** berlaku untuk file-file ctx tersebut.
- **structured-workflow** — dibuat lokal untuk repo ini, bukan salinan dari
  proyek eksternal. File skill tersebut beserta script di repo ini
  berlisensi MIT (lihat [LICENSE](LICENSE)).
- **Format skill** mengikuti dokumentasi resmi:
  [OpenCode — Skills](https://opencode.ai/docs/skills/).

## Keamanan singkat

- `SKILL.md` adalah instruksi untuk agent: baca dulu isinya sebelum memasang
  skill dari sumber lain.
- Jangan pernah ikutkan token/API key/secret ke repo ini (sudah dicegah
  dengan memeriksa isi commit sebelum `git push`).
- Repo publik: <https://github.com/rezkihunter/opencode-skills> (branch `main`).
- Lisensi: MIT untuk isi repo ini, kecuali skill ctx dari context-mode
  (Elastic License 2.0) — detail di [Sumber asli](#sumber-asli).
