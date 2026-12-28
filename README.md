# opencode-skills

Kumpulan skill OpenCode yang bisa dipasang ulang di mesin/project lain.
Skill itu file Markdown bernama `SKILL.md` berisi instruksi untuk agent —
pasang = salin folder skill ke folder skill OpenCode, tidak ada proses build.

## Isi repo

| Skill | Sumber | Ikut di repo? |
| --- | --- | --- |
| `structured-workflow` | `~/.config/opencode/skills/` (file lokal) | ✅ Ya |
| `ctx-doctor`, `ctx-stats`, `ctx-upgrade` | `~/.config/opencode/skills/` (bawaan plugin **context-mode** / ctx) | ❌ Tidak — sengaja dikecualikan, dibuat ulang otomatis oleh plugin context-mode |
| `opencode`, `report` | **Embedded / built-in** di aplikasi OpenCode | ❌ Tidak — sudah ada tanpa perlu dipasang |

Struktur repo:

```text
opencode-skills/
├── README.md                  <- dokumen ini
├── install.sh                 <- script pasang otomatis (Linux/macOS/Termux)
└── skills/
    └── structured-workflow/
        └── SKILL.md           <- isi skill, disalin apa adanya dari aslinya
```

## Syarat

1. OpenCode sudah terpasang. Cek dengan:

   ```bash
   opencode --version
   ```

   Belum punya? Ikuti petunjuk di <https://opencode.ai/>, lalu ulangi cek ini.
2. `git` hanya perlu kalau mau clone repo ini. Di Termux: `pkg install git`.
   Tanpa git pun bisa: unduh ZIP repo ini lalu ekstrak di terminal.

## Cara pasang

Ada 4 cara. Pilih **satu** saja. Cara 1 paling gampang.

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

### Cara 4 — Tanpa menyalin (lanjut / tingkat mahir)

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

### Pengguna Windows (PowerShell)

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

## Copot / uninstall skill

```bash
# global:
rm -rf ~/.config/opencode/skills/structured-workflow

# per-project (dari folder project):
rm -rf .opencode/skills/structured-workflow
```

Kalau pakai cara 4, hapus baris `"~/opencode-skills/skills"` dari array
`skills` di config, bukan menghapus folder skill.

## Kalau skill tidak muncul / tidak termuat

| Gejala | Penyebab umum & perbaikan |
| --- | --- |
| File tidak ketemu saat `ls` | Path tujuan salah. Global harus `~/.config/opencode/skills/<nama>/SKILL.md`, project harus `.opencode/skills/<nama>/SKILL.md` dari folder project. |
| Nama file huruf kecil/diubah (`skill.md`) | Harus persis `SKILL.md` (kapital semua). OpenCode hanya mengenali file bernama itu, atau `.md` di root folder `skills/`. |
| Sudah benar tapi sesi tidak berubah | Sesi lama belum baca ulang — mulai sesi OpenCode baru (langkah verifikasi no. 2). |
| Skill termuat tapi isinya versi lain | Ada ID yang sama di beberapa tempat; yang menang = sumber dengan prioritas lebih tinggi (embedded < `.claude`/`.agents` < global OpenCode < project OpenCode < config `skills`). Hapus duplikat yang tidak dipakai, atau sengaja pakai project untuk override global. |
| Folder terlalu dalam | `SKILL.md` maksimal 6 level di bawah folder `skills/`. Pola repo ini (`skills/<nama>/SKILL.md`) aman. |
| Termux tapi skill tidak ada | Pastikan memakai path `~`, bukan path desktop Linux lain. Di Termux `~/.config/opencode/skills` sudah benar apa adanya. |

## Menambah skill baru ke repo ini

1. Buat folder `skills/<id-skill>/`, lalu taruh `SKILL.md` di dalamnya.
   Folder `<id-skill>` (rename-sensitif, huruf persis) adalah ID skill-nya —
   harus sama dengan yang dipakai saat memuat, misalnya `@<id-skill>`.
2. `SKILL.md` wajib punya frontmatter `name` dan `description`, contoh:

   ```markdown
   ---
   name: Nama Skill
   description: Kapan skill ini dipakai (satu kalimat jelas, ini yang dibaca agent untuk memutuskan memuat skill).
   ---
   ```

   Setelah frontmatter, isi = instruksi skill-nya.
3. File pendukung (script/referensi/template) boleh ditaruh di folder yang
   sama di samping `SKILL.md`; path di dalam skill relatif terhadap folder itu.
4. Pasang dengan cara 1–4 di atas untuk mencoba, lalu simpan perubahan:

   ```bash
   git add . && git commit -m "tambah skill <id-skill>"
   ```

## Keamanan singkat

- `SKILL.md` adalah instruksi untuk agent: baca dulu isinya sebelum memasang
  skill dari sumber lain.
- Jangan pernah ikutkan token/API key/secret ke repo ini (sudah dicegah
  dengan memeriksa isi commit sebelum `git push`).
- Repo ini lokal dulu. Untuk menerbitkan, buat repo kosong di GitHub/GitLab
  lalu `git remote add origin <URL> && git push -u origin main`.
