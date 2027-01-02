# Panduan belajar dengan DeepTutor: dari nol hingga mandiri

Gunakan DeepTutor untuk belajar melakukan sesuatu yang sebelumnya belum bisa Anda lakukan. Ukuran kemajuan paling berguna adalah apakah Anda bisa menjelaskan alasannya, menerapkannya pada kasus baru, dan mengulanginya setelah jeda tanpa dibantu.

Panduan ini untuk konfigurasi pribadi DeepTutor 1.8.0 dengan persona `mastery-mentor`, koordinator `learning-orchestrator`, dan alat progres lokal `learning`. Berlaku untuk bidang apa pun.

## Mulai dalam lima menit

1. Buka DeepTutor seperti biasa. Jika layanan belum berjalan, jalankan `deeptutor start` di terminal, lalu buka [DeepTutor lokal](http://127.0.0.1:3782).
2. Pilih workspace **General**, buat percakapan baru, lalu pilih persona **`mastery-mentor`** dan mode **Chat** atau **Auto**.
3. Biarkan pilihan **Skills** dan **MCP** mengikuti workspace. Jangan memilih semua Skill satu per satu. Jika Anda membatasi pilihan melalui `+` atau `@`, pastikan koordinator, spesialis yang diperlukan, dan layanan `learning` tidak tersisih.
4. Salin prompt berikut. Ganti bagian dalam kurung siku. Jika belum tahu target akhirnya, cukup sebutkan bidangnya dan minta tutor mengusulkan satu kemampuan nyata.

```text
Jawab dalam bahasa Indonesia. Pertahankan istilah teknis Inggris saat berguna.
Saya ingin belajar [bidang] dari nol sampai bisa [kemampuan yang dapat diuji].
Saya punya [waktu] per sesi. Jangan menganggap saya sudah tahu prasyaratnya.

Saya setuju mencatat progres nonrahasia kursus ini dengan alat learning.
Usulkan nama kursus dan unit yang singkat, peta prasyarat, serta satu tugas akhir.
Bedakan fondasi wajib dari materi pengayaan. Setelah saya menyetujui peta,
simpan rencana dan mulai dari satu fondasi. Jangan berikan seluruh kursus sekaligus.
```

Untuk sesi berbahasa Inggris, tulis `Please answer in English.` Pengaturan bawaan aplikasi bisa mengalahkan bahasa pesan, jadi sebutkan bahasa jawaban secara eksplisit ketika berganti bahasa.

**Pilih cara mulai sebelum tutor menjelaskan materi:**

- **Benar-benar baru:** minta satu contoh lengkap dahulu. Anda tidak perlu menjalani ujian untuk mulai belajar.
- **Ingin mengukur peningkatan:** tambahkan `Sebelum mengajar, mulai baseline checkpoint tanpa contoh, petunjuk, atau kunci jawaban.` Jika sudah melihat solusi, gunakan soal lain sebagai titik awal. Jangan menyebut latihan setelah penjelasan sebagai baseline.

## Tentukan tujuan yang bisa dibuktikan

| Bidang         | Contoh tujuan akhir                  | Bukti yang bisa diperiksa                                              |
| -------------- | ------------------------------------ | ---------------------------------------------------------------------- |
| Pemrograman    | Membuat program pengolah pengeluaran | Program berjalan pada data baru dan menangani masukan keliru           |
| Bahasa Inggris | Menyampaikan keberatan dengan sopan  | Dua pesan untuk penerima berbeda, tanpa menyalin contoh                |
| Fisika         | Menafsirkan grafik gerak             | Menjelaskan satuan, arah, dan perubahan pada grafik yang belum dikenal |
| Sejarah        | Menilai dua sumber yang bertentangan | Argumen yang membedakan fakta, interpretasi, dan batas bukti           |
| Musik          | Memainkan pola ritme dengan stabil   | Rekaman atau observasi yang bisa dinilai, bukan hanya uraian teknik    |

Jika tutor belum bisa melihat, mendengar, atau menjalankan hasil kerja Anda, minta ia menyebutkan apa yang belum terverifikasi. Penjelasan tentang cara melakukan sesuatu bukan bukti bahwa Anda sudah melakukannya.

## Bangun jalur belajar yang tidak melewatkan fondasi

Untuk belajar jangka panjang, buka **Learning -> Mastery Path -> New mastery goal**. Tulis kemampuan akhir, pilih sumber yang relevan, lalu pilih **Design the outline with the tutor**. Periksa urutan di **Outline**, belajar di **Study**, dan kembali ke **Review** saat waktunya mengulang.

Gunakan satu nama kursus yang konsisten per bidang dan satu nama unit per target kecil. Misalnya, `physics` untuk kursus dan `motion-graphs` untuk unit. Tutor dapat mengusulkan nama ini. Simpan keduanya di catatan penutup agar mudah melanjutkan di percakapan baru.

| Fitur                         | Gunakan untuk                                                                                  |
| ----------------------------- | ---------------------------------------------------------------------------------------------- |
| Mastery Path                  | Peta topik, prasyarat, asesmen dan review bawaan DeepTutor                                     |
| Learning MCP                  | Bukti mandiri, bantuan yang diterima, kesalahan, audit prasyarat dan perbandingan tes per unit |
| Practice dan Question Bank    | Pengulangan soal yang sudah diperiksa dan latihan soal yang pernah salah                       |
| Notebook dan Learning Journal | Penjelasan dengan kata-kata sendiri dan catatan untuk sesi berikutnya                          |

**Mastery Path dan Learning MCP tidak otomatis menyinkronkan seluruh nilai.** Jangan meminta tutor mencatat jawaban tes yang sama sebagai latihan tambahan. Jika dua catatan berbeda, periksa soal, jawaban, bantuan, dan bukti penyimpanannya.

Untuk mencari materi yang terlewat, berikan silabus atau daftar isi dari sumber tepercaya. Audit terhadap peta yang sudah tersimpan saja tidak dapat menemukan topik yang sama sekali tidak masuk peta.

```text
Bandingkan peta kursus saya dengan silabus terlampir dan tugas akhir saya.
Pisahkan konsep yang hilang, belum diuji, masih dibantu, dan sudah mandiri.
Pilih satu prasyarat paling awal yang menghambat kemajuan saya.
Jelaskan mengapa saya membutuhkannya, lalu ajarkan atau uji satu langkah itu.
```

## Jalankan satu sesi belajar

Contoh untuk 60 menit. Jika waktu lebih pendek, kurangi jumlah konsep baru, bukan kesempatan mencoba sendiri.

| Waktu    | Kegiatan                                                                             |
| -------- | ------------------------------------------------------------------------------------ |
| 5 menit  | Tutup catatan dan jelaskan kembali satu konsep terakhir.                             |
| 10 menit | Kerjakan review yang jatuh tempo atau perbaiki satu kesalahan lama.                  |
| 15 menit | Pelajari satu konsep baru melalui contoh konkret, lalu hubungkan ke definisi formal. |
| 20 menit | Lengkapi satu langkah, kerjakan soal mandiri, lalu coba variasi baru.                |
| 5 menit  | Jelaskan mengapa metode itu bekerja dan kapan tidak cocok.                           |
| 5 menit  | Catat bukti, kesalahan dan langkah pembuka sesi berikutnya.                          |

### Saat belajar konsep baru

```text
Mulai dari satu masalah nyata yang membutuhkan konsep ini.
Tunjukkan satu contoh lengkap dengan alasan setiap langkah penting.
Jelaskan istilah, simbol dan satuan sebelum dipakai. Sebutkan batas analoginya.
Lalu berikan satu contoh berbeda dengan satu langkah untuk saya lengkapi.
Tunggu jawaban saya.
```

### Saat macet

```text
Saya masih bingung pada bagian [bagian yang sulit].
Temukan langkah terakhir saya yang benar dan kesalahan pertama setelahnya.
Bedakan masalah kosakata, notasi, konsep dan prosedur.
Gunakan cara penjelasan berbeda, ajarkan satu prasyarat yang hilang,
lalu kembalikan saya ke masalah semula.
```

Di Mastery Path, gunakan **Check prerequisites** bila tersedia. Jika perlu bantuan, minta bertahap: satu petunjuk kecil, sebagian langkah, lalu contoh lengkap. Setelah melihat solusi, tutup penjelasannya dan kerjakan soal baru.

### Saat merasa sudah paham

```text
Uji saya dengan kasus baru tanpa menyebut metode yang harus dipilih.
Jangan beri petunjuk atau jawaban sebelum saya mencoba.
Setelah saya menjawab, periksa hasil, alasan, asumsi dan batas berlakunya.
Jika saya berhasil, ubah satu kondisi supaya saya tidak bisa sekadar meniru.
```

Untuk melanjutkan ke konsep yang bergantung padanya, alat lokal memerlukan bukti mandiri atas **makna dan syarat konsep**, **alasan**, serta **penerapan atau transfer**. Bagian yang salah atau masih dibantu perlu diperiksa ulang. Lolos prasyarat belum membuktikan retensi jangka panjang.

## Gunakan sumber dan simulasi dengan benar

- **Satu buku atau paper:** buka **Learning -> Immersive Reading**. Pilih bagian yang sulit dan minta tutor menunjukkan halaman, asumsi, atau langkah yang dilewati penulis. Cocokkan dengan dokumen asli, khususnya rumus, tabel dan hasil OCR.
- **Banyak dokumen:** buat koleksi melalui **Resources -> Knowledge Center**. Sebelum mengimpor seluruh perpustakaan, uji beberapa pertanyaan yang jawabannya Anda ketahui. Lampiran Chat tidak otomatis masuk ke Knowledge Base.
- **Konsep abstrak:** minta tutor mencari aktivitas **EduHub** yang sesuai. Prediksi hasil sebelum mengubah satu variabel. Amati hasil, jelaskan perbedaannya, lalu selesaikan kasus baru tanpa simulasi.
- **Riset:** bedakan klaim penulis, data, kesimpulan tutor, dan hal yang belum diketahui. Buka sumber asli sebelum mempercayai klaim penting. Kesepakatan dua AI bukan pengganti bukti.

Aplikasi dan catatan progres lokal tidak berarti seluruh proses offline. Model cloud dan embedding DeepRelay dapat menerima bagian materi yang diproses. Jangan gunakan materi rahasia pada alur ini.

## Ukur peningkatan tanpa menipu diri sendiri

Untuk unit yang ingin Anda ukur, gunakan urutan berikut. Tutor menyusun tugas sesuai bidang; tidak ada satu bank soal wajib untuk semua mata pelajaran.

1. **Baseline:** kerjakan tugas sebelum belajar. Minta kriteria penilaian tanpa kunci. Jika belum bisa, katakan demikian. Jawaban yang tidak diberikan tidak otomatis bernilai nol.
2. **Belajar dan latihan:** setelah baseline, lakukan latihan terpisah untuk setiap konsep yang dinilai. Minta tutor mencatat tingkat bantuan yang benar. Jika statusnya `practice-required`, latihan yang diperlukan belum tercatat.
3. **Posttest:** gunakan tugas lain yang setara, dengan rubrik dan tingkat kesulitan yang sama. Kerjakan tanpa membuka catatan atau meminta petunjuk.
4. **Transfer:** coba konteks baru yang menuntut pemilihan metode. Jelaskan satu kondisi yang akan mengubah keputusan Anda.
5. **Delayed test:** kembali minimal 24 jam setelah posttest. Kerjakan sebelum membaca ulang. Beri tahu tutor jika Anda sempat berlatih. Ulangi lagi sekitar satu minggu dan satu bulan bila relevan; dua jeda terakhir adalah saran, bukan tes otomatis.

```text
Lanjutkan checkpoint kursus [course], unit [unit]. Periksa tahap yang tersimpan.
Berikan satu tugas sesuai tahap itu, tunggu pekerjaan saya, lalu nilai dengan rubrik.
Pisahkan hasil mandiri dan dibantu. Laporkan jumlah tugas yang benar-benar
sebanding, bukan hanya persentase. Jangan klaim retensi sebelum tes tertunda.
```

Rubrik awal: `0` salah atau tidak didukung bukti, `1` sebagian benar, `2` memenuhi kriteria. Skor tugas terbuka merupakan penilaian tutor, bukan verifikasi objektif otomatis. Jika tidak ada tugas mandiri yang sebanding, hasilnya **belum cukup bukti**.

## Tutup dan lanjutkan sesi

**Sebelum menutup:**

```text
Ringkas sesi ini menjadi catatan yang bisa saya pakai besok:
- Nama kursus dan unit.
- Satu kemampuan yang saya tunjukkan secara mandiri beserta buktinya.
- Bantuan yang masih diperlukan dan kesalahan yang harus diperiksa lagi.
- Satu pertanyaan review tanpa jawaban.
- Langkah pembuka berikutnya dan kapan review layak dilakukan.
Bedakan hasil yang benar-benar tersimpan dari saran yang belum dicatat.
```

**Saat kembali:**

```text
Jawab dalam bahasa Indonesia. Lanjutkan kursus [course], unit [unit].
Periksa progres yang tersedia. Mulai dengan satu pertanyaan dari ingatan
atau prasyarat yang belum kuat. Jangan tampilkan ringkasan jawaban dahulu.
```

Jika tutor tidak menemukan progres, periksa workspace, nama kursus dan unit, serta apakah layanan `learning` terhubung. Lihat aktivitas alat: `mcp_learning_record` untuk latihan, `mcp_learning_checkpoint` untuk tes, dan `mcp_learning_progress` untuk progres konsep. Status `saved: false` bukan konfirmasi penyimpanan baru. Jika ragu, minta tutor membaca ulang status sebelum mencoba mencatat lagi.

## Referensi resmi

- [Mastery Path](https://deeptutor.info/docs/learning-workspace/mastery/)
- [Practice dan Question Bank](https://deeptutor.info/docs/learning-workspace/questions/)
- [Immersive Reading](https://deeptutor.info/docs/learning-workspace/reading/)
- [Knowledge Center](https://deeptutor.info/docs/learning-workspace/knowledge/)
- [Skills dan EduHub](https://deeptutor.info/docs/customize/skills/)

Dokumentasi resmi menjelaskan fitur bawaan. Persona, koordinator, dan alat `mcp_learning_*` dalam panduan ini adalah tambahan pada instalasi pribadi Anda.
