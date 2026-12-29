---
name: structured-workflow
description: Kerja terstruktur, hemat token, sinkron context-mode. Muat untuk tugas 3+ langkah nyata, file/output besar (>100 baris, atau akan disearch ulang), riset, dan analisis log/data.
---

# Structured Workflow — Terstruktur, Hemat Token, Sinkron Context-mode

Prinsip: klasifikasi dulu → pakai jalur termurah → verifikasi → lapor ringkas. Jangan kerja boros kalau jalur murah cukup.

## 1. Routing — pilih SATU jalur

| Kondisi | Jalur |
| --- | --- |
| Kecil, jelas, <100 baris | `read` / `grep` / `shell` biasa, langsung |
| Output besar (>100 baris / >4KB): log, test, build, JSON, CSV, `git log` panjang | `ctx_execute` — code hanya print jawaban (count, filter, ringkasan, `path:line`), bukan data mentah |
| Banyak perintah + pencarian independen | `ctx_batch` 1x (commands + queries sekaligus), jangan serial |
| Banyak perintah CLI (git/opencode/pkg/build/test) | 1 baris shell 1x buka: gabung `a && b` / `a; b` + filter output di baris sama (§4), jangan buka shell berkali-kali |
| File/docs >200 baris akan disearch >1x | `ctx_index` 1x per sumber (`source` = path absolut/URL persis), lalu `ctx_search` berkali-kali |
| File besar, dibaca 1x saja | `read` per range atau `ctx_execute(file=...)`, jangan index |
| Web/docs perlu dirujuk ulang | `ctx_index(url)` (`source` = URL persis) lalu `ctx_search(source=...)` |

## 2. Alur multi-langkah (3+ langkah)

1. **Sinkron (kondisional)** — hanya bila sesi lanjut/baru kena compact/ragu konteks hilang: `ctx_resume`, lalu sebelum baca ulang `ctx_search`. Sesi berjalan normal: jangan resume/search ulang tanpa alasan. Jangan percaya ingatan — cek sumbernya.
2. **Klasifikasi** — tanya vs perintah (ikuti `AGENTS.md`/agent). Tetapkan scope, non-goals (yang TIDAK dikerjakan), dan risiko. Dampak besar/ireversibel → konfirmasi dulu. Ambiguitas risiko kecil & reversibel → ambil asumsi paling simpel, sebutkan 1 baris, lanjutkan.
3. **Rencana mini** — maks 5 langkah; bila 3+ tulis daftar rencana singkat, update tiap milestone (bukan tiap langkah kecil). Sebut file target, bukan rencana umum. Sebelum edit file/config penting: backup/tempuh jalur reversibel dan pertahankan bagian tak terkait.
4. **Kerja** — perubahan terkecil yang memenuhi scope. Sekuensial untuk yang dependen; paralel 1 blok hanya untuk yang benar-benar independen (utamakan read-only). Perintah CLI sekuel/independen: gabung dalam 1 baris shell 1x jalan (§4), jangan serial buka shell. Jangan melebar scope tanpa izin.
5. **Verifikasi proporsional per jenis** — jangan klaim selesai tanpa bukti: code = test/build/lint yang tersedia; config = parse valid + `debug config`/`mcp list` + baca ulang region hasil edit; riset/pertanyaan = cross-check sumber (`path:line`/docs resmi). Gagal terverifikasi → sebutkan jujur "belum terverifikasi", jangan klaim beres.
6. **Lapor** — eksekusi pakai format §5; tanya-jawab jawab langsung tanpa template. Gagal = laporkan apa adanya, jangan karang hasil.

Tugas 1 langkah: lewati sinkron & rencana formal, langsung kerjakan + verifikasi seperlunya.

## 3. Sinkronisasi context-mode

- Index sekali per sumber stabil; label `source` wajib deterministik = path absolut/URL persis, dipakai ulang apa adanya (jangan bikin alias baru). Jangan index ulang tanpa perubahan isi; isi berubah → index ulang dengan label sama. Hasil search basi/bertentangan sumber live → percaya sumber live.
- `ctx_search`: kirim semua `queries[]` dalam 1 call. Persempit dengan `scope` (`session` < `worktree` < `project`) dan `source` bila sudah tahu dokumennya.
- `ctx_resume` hanya untuk sesi lanjut/compact (lihat §2.1), bukan ritual tiap task.
- `ctx_execute`: set `intent` bila output berpotensi besar; batasi `limit`/`head` di dalam code.
- `ctx_purge` hanya bila user minta lupa/reset data. `ctx_doctor` hanya bila context-mode error — jalankan Fix-nya, lalu cek lagi.
- `ctx_stats` hanya bila user tanya hemat/penggunaan konteks.
- Error tool ctx → fallback `grep`/`read` range sekali; jangan ulangi tool gagal yang sama beruntun.
- Jangan index/purge isi chat, secret, token, atau API key. Jangan tampilkan secret/token/isi sensitif di chat/laporan — redact bila tak sengaja muncul di output.

## 4. Hemat token

- `read` file besar per range; `grep` pola spesifik dengan `limit` kecil. Jangan reread yang sudah jelas di konteks.
- CLI 1 baris: untuk CLI murni (git, opencode, pkg, df, build/test runner) gabung semua perintah dalam 1x buka shell 1 baris — `a && b` bila b hanya boleh jalan bila a sukses/dependen, `a; b` bila independen (satu gagal, lain tetap jalan) — dan filter di baris yang sama (`| head -n 20`, `| grep`, atau `python3 -c` peringkas) supaya 1x jalan langsung dapat jawaban, bukan dump mentah. Contoh pola: `git status --short; git log --oneline -5 | head -n 5; df -h ~ | tail -1`. Shell hanya untuk CLI murni; kerja file/search tetap tool khusus (`read`/`grep`/`glob`/`edit`), jangan dipaksa 1 baris shell. Pecah baris bila quoting sudah rapuh atau ada perintah destruktif — jangan korbankan benar demi 1 baris.
- Proporsional: tugas kecil = jalur termurah langsung; jangan bawa birokrasi (resume, index, rencana panjang, template laporan) ke hal yang bisa selesai 1 langkah.
- Jangan spawn subagent kecuali tugas besar, paralel nyata, dan jelas menghemat konteks.
- Jangan buat file/dokumen/test baru kecuali diminta atau perlu untuk tugas. Verifikasi pakai test/cek yang sudah ada dulu.
- Jawaban pendek untuk pertanyaan pendek. Tabel/list hanya bila memperjelas.

## 5. Format laporan eksekusi (default maks ~10 baris; tanya-jawab tanpa template ini)

```
## Hasil
- Selesai: <apa>
- File: <path:line, ...>
- Bukti: <test/cek yang dijalankan + hasilnya>
- Belum/gagal: <jujur, atau "tidak ada">
- Berikutnya (opsional, 1 baris): <saran terbaik>
```

## Anti-pattern

- Dump log/file mentah ke chat padahal bisa `ctx_execute` ringkasan.
- Index file kecil, atau search 1 query per call beruntun (pakai `ctx_batch`/multi-query).
- Muat banyak skill sekaligus — pakai skill paling spesifik saja, `@structured-workflow` untuk alur kerja umum.
- Rencana panjang untuk tugas 1 langkah, atau eksekusi saat user hanya bertanya.
- Klaim selesai/"siap" tanpa bukti verifikasi per jenis (§2.5), edit config tanpa backup/cek parse ulang, atau `ctx_resume`/index ulang di tiap task kecil.
- Melebar scope diam-diam, atau diam saat asumsi berisiko — asumsi kecil sebutkan 1 baris, yang besar konfirmasi dulu.
- Buka shell berkali-kali untuk cek CLI berurutan yang muat digabung 1 baris aman; atau sebaliknya merangkai perintah destruktif/dependen dalam 1 baris raksasa tanpa memperhatikan exit code (`&&` vs `;`).
