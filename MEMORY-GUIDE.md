# MEMORY-GUIDE.md — Panduan Penggunaan MEMORY.md

Dokumen ini menjelaskan cara membaca dan mengupdate MEMORY.md dengan benar,
baik untuk kamu sebagai pengguna maupun untuk Claude Code sebagai pelaksana task.

---

## Untuk Kamu (Pengguna)

### Memulai Sesi Baru

Setiap kali membuka sesi Claude Code baru, awali dengan prompt ini:

```
Baca file-file berikut sebelum melakukan apapun:
1. MEMORY.md — pahami status project dan apa yang sudah dikerjakan
2. CLAUDE.md — refresh konteks dan aturan project
3. docs/10-project-structure.md — ingat kembali lokasi file

Setelah membaca, rangkum dalam 3 kalimat:
- Fase apa yang sedang berjalan
- Task terakhir yang selesai
- Task apa yang akan dikerjakan sekarang

Tunggu konfirmasi saya sebelum mulai mengerjakan apapun.
```

### Mengakhiri Sesi

Sebelum menutup sesi, kirim prompt ini ke Claude:

```
Sesi ini akan ditutup. Update MEMORY.md dengan:
1. Tandai task yang selesai di tabel progress (✅)
2. Catat semua keputusan teknis yang dibuat selama sesi ini
3. Catat semua file baru yang dibuat beserta pathnya
4. Catat masalah yang belum selesai (jika ada)
5. Tulis ringkasan sesi di bagian "Catatan Sesi Terakhir"

Tampilkan draf updatenya dulu — jangan langsung tulis ke file.
Saya akan review dan konfirmasi sebelum kamu menyimpannya.
```

### Kapan Harus Update MEMORY.md

Update MEMORY.md di dua momen:
- **Akhir setiap task** — tandai status task yang baru selesai
- **Akhir setiap sesi** — tulis catatan sesi dan catat masalah terbuka

Jangan update di tengah task yang belum selesai.

---

## Untuk Claude Code

### Format Update Tabel Progress

Ubah status task dari `⏳ Belum` menjadi salah satu dari:

| Simbol | Arti | Kapan digunakan |
|--------|------|----------------|
| ✅ Selesai | Task selesai tanpa masalah | Semua langkah task terpenuhi |
| ⚠️ Selesai (ada catatan) | Task selesai tapi ada hal yang perlu diperhatikan | Ada workaround, asumsi, atau keterbatasan |
| 🔄 Sedang dikerjakan | Task belum selesai di sesi ini | Sesi ditutup di tengah task |
| ❌ Gagal | Task tidak bisa diselesaikan | Ada blocking error yang perlu diselesaikan dulu |

Isi kolom Tanggal dengan format: DD/MM/YYYY
Isi kolom Catatan dengan maksimal 1 kalimat.

### Format Keputusan Teknis

```
**[Kode Task] Judul keputusan singkat**
- Konteks: mengapa keputusan ini perlu dibuat
- Keputusan: apa yang dipilih
- Alasan: mengapa pilihan ini yang diambil
- Dampak: file mana yang terpengaruh
```

### Format Daftar File yang Sudah Dibuat

```
- `path/file.tsx` — deskripsi singkat fungsi file ini (Task X.X)
```

### Format Masalah Terbuka

```
**[M-XX] Judul masalah singkat** (ditemukan di Task X.X)
- Deskripsi: apa yang terjadi
- Lokasi: file dan baris yang bermasalah (jika diketahui)
- Langkah berikutnya: apa yang perlu dilakukan
- Prioritas: Tinggi / Sedang / Rendah
```

### Format Catatan Sesi Terakhir

```
**Sesi [DD/MM/YYYY] — Task [X.X] sampai [X.X]**
- Task yang selesai: [list task]
- Keputusan penting: [1-2 keputusan terpenting sesi ini]
- Masalah ditemukan: [ada/tidak ada — jika ada, nomor masalah]
- Untuk sesi berikutnya: mulai dari Task [X.X] — [apa yang perlu dilakukan pertama]
```

---

## Aturan yang Tidak Boleh Dilanggar

- Jangan pernah menghapus baris dari tabel progress — ubah statusnya saja
- Jangan update MEMORY.md di tengah task yang belum selesai
- Selalu tampilkan draf update ke pengguna sebelum menyimpan ke file
- Masalah yang sudah selesai dihapus dari "Masalah Terbuka", bukan dicoret