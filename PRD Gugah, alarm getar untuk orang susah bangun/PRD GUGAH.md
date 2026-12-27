# PRD Gugah, alarm getar untuk orang susah bangun

Dec 27, 2026 · @Sulthonika Mahfudz Al Mujahidin

Gugah adalah alarm Android ringan tanpa server yang bergetar menghentak mengikuti irama nada dering dan baru berhenti setelah pemiliknya menggoyangkan HP lalu berjalan. Dokumen ini adalah acuan tunggal bagi agen Claude Code yang menulis kodenya.

## 1. Masalah dan sasaran

Alarm biasa bisa dimatikan dengan satu sentuhan sambil setengah sadar, sehingga pemiliknya tidur lagi. Gugah menutup celah itu lewat getaran yang menghentak sesuai lagu, tugas fisik yang memaksa badan bergerak, dan cek ulang beberapa menit setelah alarm berhenti.

| Sasaran | Target | Cara mengukur |
| --- | --- | --- |
| Alarm berbunyi tepat waktu | 30 dari 30 alarm uji, terlambat paling lama 5 detik | Log waktu jadwal dan waktu bunyi |
| Pemilik benar-benar bangun | 12 dari 14 hari tanpa alarm kedua | Layar Riwayat |
| Alarm tidak bisa dibungkam asal-asalan | 0 kejadian alarm berhenti di luar transisi resmi pada bagian 4 | Riwayat dan uji di HP asli |

Di luar cakupan versi 1: iPhone, akun pengguna, server, penyimpanan awan, rilis Play Store, pelacakan tidur, jam pintar, dan iklan.

## 2. Keputusan produk

Baris berlabel “Pemilik” sudah diputuskan dan tidak boleh diubah agen. Baris berlabel “Usulan” adalah nilai bawaan yang dipakai sampai pemilik mengubahnya di bagian 14.

| Hal | Keputusan | Asal |
| --- | --- | --- |
| Perangkat | Android dulu, untuk semua merek. HP acuan untuk uji: Redmi Note 11. iPhone tidak dikerjakan di versi 1 | Pemilik |
| Kerangka kerja | Flutter dengan bagian native Kotlin | Pemilik (Flutter), Usulan (Kotlin) |
| Tantangan | Goyangkan HP dengan kuat, lalu berjalan | Pemilik |
| Tombol power dan volume | Tidak menghentikan alarm | Pemilik |
| Snooze | Tidak ada | Pemilik |
| Setelah HP dinyalakan ulang | Alarm berbunyi lagi | Pemilik |
| Cek ulang | Ada, beberapa menit setelah alarm berhenti | Pemilik |
| Sumber getaran | Otomatis dari nada dering, ditambah getaran buatan sendiri yang keseringannya bisa diatur | Pemilik |
| Target tantangan | 20 goyangan lalu 30 langkah | Pemilik |
| Jeda cek ulang | 5 menit, dijawab dalam 60 detik | Pemilik |
| Batas bunyi | 60 menit per putaran, lalu berhenti dan dicatat gagal bangun | Usulan |
| Jalan darurat | Tahan tombol selama 60 detik tanpa lepas | Pemilik |
| Sirene cadangan | Menyala setelah 2 menit tanpa gerakan | Usulan |
| Versi Android | Minimum Android 8.0 (API 26), target API 36 | Usulan |
| Nama aplikasi | Gugah, bahasa Jawa untuk membangunkan | Usulan |
| Kunci malam | Alarm terkunci mulai 30 menit sebelum berbunyi, dibuka hanya lewat tantangan | Pemilik |
| Server, akun, dan internet | Tidak ada. Seluruh fitur berjalan di HP | Pemilik |
| Bobot aplikasi | Seringan mungkin, dengan batas terukur L1 sampai L5 di bagian 5 | Pemilik |
| Batas 300 baris | Berlaku untuk semua berkas kode tanpa kecuali. Berkas bukan kode bebas | Pemilik |

## 3. Batas platform

Tombol power tidak akan menghentikan alarm, tetapi Android tidak mengizinkan aplikasi biasa mencegah HP dimatikan total. Gugah menjawabnya dengan berbunyi lagi begitu HP menyala.

| Kejadian | Perilaku sistem | Penanganan Gugah |
| --- | --- | --- |
| Tombol power ditekan sekali | Layar mati, suara tetap jalan, tetapi [sistem membersihkan semua getaran](https://gitlab.e.foundation/e/os/android_packages_apps_DeskClock/-/commit/2240c959796d1a8737a94ef3029f17d9a736491c) | Layanan mendengar `ACTION_SCREEN_OFF` dan menyalakan getaran lagi dalam 1 detik |
| Tombol volume ditekan | Volume alarm turun | Volume dikembalikan ke tingkat yang ditentukan dalam 1 detik |
| HP dimatikan lewat menu power | Semua aplikasi berhenti, tidak bisa dicegah | Sesi tersimpan, alarm berbunyi lagi setelah HP menyala, termasuk [sebelum kunci layar dibuka](https://developer.android.com/privacy-and-security/direct-boot) |
| Aplikasi digeser dari recent apps | Sebagian merek, termasuk Xiaomi, dapat ikut mematikan prosesnya | Alarm jaring pengaman setiap 60 detik menghidupkan layanan lagi |
| Paksa berhenti lewat Pengaturan | Semua jadwal terhapus sampai aplikasi dibuka lagi, tidak bisa dicegah | Tidak ada. Dijelaskan di layar Kesiapan |
| Aplikasi dicopot atau baterai habis | Alarm hilang, tidak bisa dicegah | Tidak ada. Dijelaskan di layar Kesiapan |
| Motor getar HP lemah | Aplikasi tidak bisa melampaui [tenaga maksimum perangkat](https://developer.android.com/develop/ui/views/haptics/custom-haptic-effects) | Hentakan dibuat terasa lewat kontras getar dan jeda |

### Suara tetap wajib mendampingi getaran

Getaran saja berisiko tidak cukup. Dalam [uji terhadap 38 orang dengan gangguan pendengaran](https://vu-9.eprints-hosting.org/1685/1/strobe_lights.pdf), bunyi gelombang kotak 520 Hz pada 75 dBA membangunkan lebih dari 90% peserta dari tidur dalam, sedangkan penggetar bantal dan kasur gagal membangunkan 17 sampai 20%.

Pesertanya berbeda dari pemilik aplikasi dan penggetar kasur berbeda dari motor HP, jadi angka itu dipakai sebagai petunjuk arah. Dari situ versi 1 selalu memadukan suara dan getaran, dan sirene cadangannya memakai 520 Hz.

## 4. Alur alarm

Satu sesi alarm melewati dua tantangan dan satu cek ulang sebelum dinyatakan selesai.

![Diagram: Alarm baru selesai setelah lolos cek ulang (alur satu sesi alarm, jalur normal dan putaran ulang)](images/chart-b4c235df7353d722.png)

+ Terjadwal · menunggu waktu alarm
+ Goyang · bunyi dan getar penuh
+ Langkah · turun dari kasur, berjalan
+ Jeda cek · senyap selama 5 menit
+ Cek ulang · masih bangun?
+ Selesai (highlighted) · dicatat di riwayat
+ tombol ditahan 3 detik
+ Terjadwal → Goyang
+ Goyang → Langkah
+ Langkah → Jeda cek: 30 langkah sah
+ Jeda cek → Cek ulang
+ Cek ulang → Selesai
+ Cek ulang → Goyang: 60 detik tidak dijawab, alarm berbunyi lagi

### Tabel transisi resmi

Tabel ini adalah kontrak untuk `MesinTahap`. Transisi yang tidak tercantum harus ditolak dan dicatat ke log.

| Dari | Pemicu | Ke | Efek |
| --- | --- | --- | --- |
| TERJADWAL | Waktu alarm tiba | GOYANG | Layanan mulai, sesi disimpan, bunyi dan getar menyala |
| GOYANG | 20 goyangan sah | LANGKAH | Hitungan direset untuk langkah |
| LANGKAH | 30 langkah sah | JEDA\_CEK | Bunyi dan getar berhenti, volume asli kembali, cek ulang dijadwalkan |
| JEDA\_CEK | 5 menit berlalu | CEK\_ULANG | Layar dan notifikasi muncul, getar pendek, hitung mundur 60 detik |
| CEK\_ULANG | Tombol “Saya sudah bangun” ditahan 3 detik | SELESAI | Riwayat mencatat BANGUN |
| CEK\_ULANG | 60 detik tanpa jawaban | GOYANG | Putaran baru, hitungan mulai dari nol |
| GOYANG, LANGKAH | 60 menit berbunyi dalam satu putaran | SELESAI | Riwayat mencatat TIDAK\_TERBANGUN |
| GOYANG, LANGKAH, CEK\_ULANG | Jalan darurat | SELESAI | Riwayat mencatat DARURAT |
| GOYANG, LANGKAH, JEDA\_CEK, CEK\_ULANG | Proses mati atau HP dinyalakan ulang | Tahap yang sama | Dilanjutkan dari sesi tersimpan |

### Aturan yang selalu berlaku

- Hanya ada satu sesi aktif. Alarm lain yang jatuh tempo saat sesi berjalan dicatat ke log dan dijadwalkan ke waktu berikutnya.
- Alarm yang sedang memiliki sesi aktif tidak bisa diubah, dimatikan, atau dihapus.
- Setiap perubahan tahap disimpan sebelum efeknya dijalankan. Hitungan goyangan dan langkah disimpan setiap 5 hitungan.
- Setelah SELESAI, alarm berulang dijadwalkan ke hari berikutnya dan alarm sekali pakai menjadi nonaktif.

### Kunci malam

Kunci malam menutup celah saat pemilik terbangun sebentar lalu mematikan alarm lebih dulu.

- Mulai 30 menit sebelum berbunyi, alarm aktif tidak bisa dimatikan, diubah, atau dihapus dari aplikasi.
- Untuk membukanya, pemilik menyelesaikan tantangan yang sama dengan alarm itu, yaitu goyangan lalu langkah. Prosesnya senyap dan berlangsung selama layar Kunci malam terbuka.
- Setelah tantangan selesai, alarm itu terbuka selama 2 menit, lalu terkunci lagi.
- Keluar dari layar membatalkan hitungan. Waktu alarm yang tiba di tengah proses juga membatalkannya, dan sesi dering mulai seperti biasa.
- Alarm yang baru disimpan tetap bisa diperbaiki selama 2 menit, walaupun waktunya sudah dekat.
- Status terkunci selalu dihitung dari jadwal dan waktu saat ini. Tidak ada tahap baru di `MesinTahap`.

## 5. Kebutuhan fungsional

P0 wajib ada agar aplikasi layak dipakai membangunkan orang. P1 dikerjakan setelah seluruh P0 lolos uji di HP asli.

### Alarm

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| A1 | P0 | Membuat, mengubah, mengaktifkan, dan menghapus alarm dengan jam, hari berulang, label, dan nada | Data tetap utuh setelah aplikasi ditutup dan HP dinyalakan ulang |
| A2 | P0 | Menjadwalkan alarm lewat `AlarmManager.setAlarmClock` | Berbunyi paling lambat 5 detik dari jadwal saat HP terkunci semalaman |
| A3 | P0 | Menghitung ulang jadwal saat jam atau zona waktu berubah | Alarm 05.00 tetap berbunyi pada 05.00 waktu setempat |
| A4 | P0 | Membunyikan alarm yang terlewat karena HP mati | HP yang menyala paling lama 60 menit setelah jadwal langsung membunyikan alarm itu |
| A5 | P1 | Menampilkan sisa waktu setelah alarm disimpan | Muncul teks seperti “Berbunyi dalam 7 jam 12 menit” |

### Suara

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| B1 | P0 | Memutar nada di jalur alarm | Terdengar dari speaker HP saat mode senyap aktif dan saat TWS terhubung |
| B2 | P0 | Menaikkan volume dari 30% ke 100% dalam 15 detik, lalu menjaganya | Tombol volume tidak mengubah hasil akhir. Volume alarm semula kembali setelah sesi selesai |
| B3 | P0 | Memakai nada bawaan saat berkas pilihan rusak atau hilang | Alarm tidak pernah senyap dan penyebabnya tercatat di log |
| B4 | P0 | Mengganti nada dengan sirene gelombang kotak 520 Hz setelah 2 menit tanpa gerakan sah | Sirene berhenti dan nada pilihan kembali setelah gerakan sah pertama |
| B5 | P0 | Menjeda bunyi dan getar selama panggilan telepon | Berlanjut paling lambat 3 detik setelah panggilan berakhir |

### Tantangan

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| T1 | P0 | Menghitung goyangan kuat dari akselerometer | Satu ayunan keras dihitung satu. HP yang hanya bergetar di atas meja menghasilkan 0 |
| T2 | P0 | Menghitung langkah dari `TYPE_STEP_DETECTOR` | 30 langkah berjalan biasa terbaca 27 sampai 33 |
| T3 | P0 | Menolak langkah palsu | Mengocok HP sambil rebahan selama 30 detik menghasilkan paling banyak 5 langkah |
| T4 | P0 | Menghentikan getaran dan menurunkan suara ke 50% selama langkah berjalan | Kembali penuh setelah 5 detik tanpa langkah |
| T5 | P0 | Tetap menghitung saat layar mati atau terkunci | Kemajuan terlihat di notifikasi |
| T6 | P0 | Menghitung langkah dari akselerometer saat izin atau sensor langkah tidak tersedia | 30 langkah berjalan biasa terbaca 24 sampai 36. Batas curang pada T3 tetap berlaku |

T4 ada karena motor getar menambah derau pada sensor langkah. Efek sampingnya bagus: berjalan langsung terasa sebagai hadiah.

### Penjagaan dari kabur

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| G1 | P0 | Tidak menyediakan tombol snooze atau matikan di layar maupun notifikasi | Tombol kembali, tombol beranda, dan geser notifikasi tidak menghentikan bunyi |
| G2 | P0 | Bertahan dari tombol power | Ditekan 10 kali berturut-turut, bunyi dan getar tetap berjalan |
| G3 | P0 | Melanjutkan sesi setelah HP dinyalakan ulang | Berbunyi paling lambat 30 detik setelah layar kunci muncul, tanpa membuka kunci |
| G4 | P0 | Menghidupkan layanan yang dimatikan sistem | Berbunyi lagi paling lambat 90 detik setelah proses dimatikan |
| G5 | P0 | Melakukan cek ulang 5 menit setelah tantangan selesai | Tanpa jawaban selama 60 detik, alarm berbunyi penuh lagi |
| G6 | P0 | Menyediakan jalan darurat dengan menahan tombol 60 detik | Jari terangkat berarti hitungan kembali ke nol. Pemakaian tercatat di riwayat |
| G7 | P0 | Mengunci alarm mulai 30 menit sebelum berbunyi sesuai aturan Kunci malam di bagian 4 | Sakelar, ubah, dan hapus ditolak sampai tantangan selesai, termasuk setelah HP dinyalakan ulang |

Jalan darurat diperlukan untuk keadaan nyata, misalnya kaki cedera atau sensor rusak saat berada di tempat umum.

### Kesiapan dan riwayat

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| K1 | P0 | Memeriksa semua izin dan pengaturan pada bagian 10 | Alarm tidak bisa diaktifkan selama ada syarat P0 yang belum terpenuhi |
| K2 | P0 | Menyediakan uji alarm 60 detik lagi dengan layar terkunci | Hasil uji terakhir dan tanggalnya terlihat di layar Kesiapan |
| K3 | P1 | Menampilkan riwayat 90 sesi terakhir | Setiap baris memuat tanggal, jam bunyi, lama sampai bangun, dan hasil |

### Ringan dan tanpa server

| ID | Prioritas | Kebutuhan | Kriteria terima |
| --- | --- | --- | --- |
| L1 | P0 | Berjalan sepenuhnya di HP | Semua fitur bekerja dalam mode pesawat. Manifest rilis tidak memuat izin `INTERNET` |
| L2 | P0 | Berukuran kecil | APK rilis arm64 dari `flutter build apk --split-per-abi` paling besar 15 MB |
| L3 | P0 | Diam total di luar sesi | Tidak ada layanan atau sensor yang aktif selain saat dering, pratinjau, dan Kunci malam terbuka |
| L4 | P0 | Menganalisis setiap nada satu kali saja | Mengubah pengaturan getaran tidak mendekode ulang lagu |
| L5 | P0 | Membatasi penyimpanan | Satu salinan nada paling besar 20 MB. Salinan yang tidak dipakai alarm mana pun dihapus saat alarm disimpan |

## 6. Mesin getaran

Getaran berasal dari dua lapis: hentakan otomatis yang dibaca dari lagu, dan getaran tambahan yang ditaruh sendiri oleh pemilik. Keduanya digabung menjadi satu pola yang diputar selaras dengan suara.

### Yang bisa diatur pemilik

| ID | Prioritas | Pengaturan | Pilihan |
| --- | --- | --- | --- |
| R1 | P0 | Kerapatan, yaitu seberapa sering HP menghentak | 5 tingkat, bawaan tingkat 4 |
| R2 | P0 | Kekuatan, yaitu seberapa keras dan panjang tiap hentakan | 3 tingkat, bawaan tingkat 3 |
| R3 | P0 | Getaran tambahan pada detik tertentu | Paling banyak 20, panjang 50 sampai 1000 ms, kekuatan 1 sampai 255 |
| R4 | P0 | Pengulangan getaran tambahan | Sekali saja, atau berulang setiap 200 sampai 5000 ms |
| R5 | P0 | Pratinjau suara dan getaran bersamaan | Tombol coba dan henti, garis waktu ikut bergerak |

### Dari lagu menjadi hentakan

1. Salin berkas nada ke penyimpanan terlindung perangkat, supaya tetap terbaca sebelum kunci layar dibuka dan saat berkas asli terhapus.
2. Dekode dengan `MediaExtractor` dan `MediaCodec` menjadi PCM mono. Batasi 120 detik pertama, dan putar ulang nada pada batas yang sama.
3. Saring frekuensi rendah di bawah 150 Hz, lalu hitung energinya per bingkai 20 ms. Simpan deret energi ini satu kali untuk setiap nada.
4. Tandai hentakan saat energi melampaui ambang dikali rata-rata bergerak 1 detik, dan jaraknya dari hentakan sebelumnya memenuhi jarak minimal.
5. Ubah energi hentakan menjadi kekuatan antara batas bawah dan 255, relatif terhadap persentil ke-95 lagu itu.
6. Isi bagian yang kosong lebih dari 2 detik dengan denyut tetap sesuai jarak minimal. Lagu yang tenang tetap bergetar.
7. Gabungkan dengan getaran tambahan. Pada tumpang tindih, kekuatan terbesar yang dipakai.
8. Sisakan jeda minimal 60 ms sebelum hentakan berikutnya dengan memotong ekor hentakan. Panduan Android menyebut [jeda sekitar 50 ms atau lebih](https://developer.android.com/develop/ui/views/haptics/custom-haptic-effects) agar terasa terpisah.

Langkah 4 sampai 8 adalah fungsi murni dan berjalan ulang setiap kali pengaturan berubah. Pola tidak disimpan, karena selalu bisa dihitung lagi dari deret energi dan pengaturan alarm.

### Nilai awal parameter

Nilai ini adalah titik mulai dan disetel ulang bersama pemilik pada tahap 2. Semuanya tinggal di satu berkas konstanta.

| Kerapatan | Ambang terhadap rata-rata | Jarak minimal |
| --- | --- | --- |
| 1 Jarang | 1,80 kali | 1000 ms |
| 2 Santai | 1,60 kali | 700 ms |
| 3 Sedang | 1,40 kali | 450 ms |
| 4 Rapat | 1,25 kali | 300 ms |
| 5 Tanpa ampun | 1,10 kali | 180 ms |

| Kekuatan | Panjang hentakan | Batas bawah kekuatan |
| --- | --- | --- |
| 1 Ringan | 80 ms | 120 |
| 2 Kuat | 140 ms | 180 |
| 3 Hebat | 220 ms | 255 |

### Pemutaran

- Pola dikirim per jendela 5 detik lewat `VibrationEffect.createWaveform`. Setiap jendela dipotong berdasarkan posisi pemutar suara saat itu, sehingga selisih waktu tidak menumpuk.
- Event layar mati dan layar menyala memicu pengiriman ulang jendela dari posisi suara saat itu.
- Pada perangkat dengan `hasAmplitudeControl()` bernilai salah, pola dikirim sebagai nyala dan mati saja. Kekuatan lalu dibedakan lewat panjang hentakan.
- Atribut pemakaian getaran dan suara adalah alarm (`USAGE_ALARM`).
- Saat sirene cadangan aktif, pola memakai kerapatan 5 dan kekuatan 3 tanpa mengubah pengaturan tersimpan.

### Kriteria terima

- Nada 120 detik selesai dianalisis paling lama 10 detik di HP pemilik, di luar thread utama.
- Selisih antara jadwal hentakan dan ketukan suara rata-rata paling besar 60 ms menurut log.
- Mengubah kerapatan memperbarui garis waktu dalam 200 ms.
- Pemilik bisa membedakan tingkat 1, 3, dan 5 dengan mata tertutup.

## 7. Layar aplikasi

Ada tujuh layar, dan layar Berdering dirancang untuk mata yang baru terbuka.

| Layar | Isi | Perilaku penting |
| --- | --- | --- |
| Daftar alarm | Kartu alarm dengan jam, hari, nada, dan sakelar aktif | Peringatan menetap di atas daftar selama Kesiapan belum lengkap |
| Ubah alarm | Jam, hari, label, nada, target goyangan, target langkah | Tombol simpan tetap terlihat. Perubahan yang belum disimpan dikonfirmasi sebelum keluar |
| Atur getaran | Garis waktu hentakan, pengatur kerapatan dan kekuatan, daftar getaran tambahan | Ketuk garis waktu untuk menambah getaran pada detik itu |
| Berdering | Jam, perintah tunggal, angka kemajuan, tombol jalan darurat kecil di bawah | Muncul di atas layar kunci. Hanya menampilkan keadaan dari native |
| Kesiapan | Daftar periksa izin, pengaturan khusus merek HP, tombol uji alarm | Setiap baris membuka halaman pengaturan yang tepat |
| Riwayat (P1) | 90 sesi terakhir | Hanya baca |
| Kunci malam | Perintah tunggal dan angka kemajuan | Terbuka saat alarm terkunci disentuh. Senyap, dan keluar dari layar membatalkan hitungan |

### Aturan tampilan

- Tema gelap sebagai satu-satunya tema versi 1, dengan satu warna aksen.
- Angka kemajuan di layar Berdering minimal 96 sp, perintahnya paling banyak 4 kata, misalnya “Goyangkan HP” atau “Jalan sekarang”.
- Bidang sentuh minimal 56 dp. Kontras teks minimal 4,5 banding 1.
- Semua teks berbahasa Indonesia dan tersimpan di satu berkas teks.
- Warna, jarak, dan ukuran huruf hanya berasal dari berkas tema.

### Komponen bersama

Komponen berikut sudah pasti dipakai di lebih dari satu tempat, jadi dibuat satu kali di `bersama/komponen`.

| Komponen | Dipakai di |
| --- | --- |
| `TombolUtama` | Ubah alarm, Atur getaran, Kesiapan |
| `PengaturTingkat` | Kerapatan, kekuatan, target goyangan, target langkah |
| `TombolTahan` | Jalan darurat dan jawaban cek ulang |
| `BarisInformasi` | Kesiapan dan Riwayat |
| TampilanTantangan | Berdering dan Kunci malam |

## 8. Arsitektur

Semua yang harus hidup saat aplikasi tertutup ditulis di Kotlin: jadwal, bunyi, getaran, sensor, dan data. Flutter hanya menampilkan keadaan dan mengirim perintah. Pembagian ini membuat alarm tetap bekerja sebelum Flutter sempat menyala.

### Teknologi

| Bagian | Pilihan | Alasan |
| --- | --- | --- |
| Antarmuka | [Flutter 3.50](https://docs.flutter.dev/release/whats-new) dengan Dart 3.14 | Rilis terbaru per 11 November 2026 |
| Keadaan layar | `ChangeNotifier` dan `ListenableBuilder` bawaan | Tujuh layar tidak membutuhkan paket tambahan |
| Jembatan | `MethodChannel` dan `EventChannel` bawaan, data dikirim sebagai JSON | Tidak ada kode hasil generator, jadi seluruh kode mematuhi batas 300 baris |
| Penyimpanan | Berkas JSON lewat `AtomicFile` di penyimpanan terlindung perangkat | Datanya puluhan baris dan harus terbaca sebelum kunci layar dibuka |
| Pemutar suara | `MediaPlayer` | Cukup untuk satu berkas lokal yang diulang |
| Asinkron native | Kotlin coroutines | Analisis nada harus lepas dari thread utama |
| Uji | `flutter_test` dan JUnit | Bawaan ekosistem |

Aplikasi berjalan tanpa plugin Flutter pihak ketiga. Pemilih berkas, izin, sensor, dan getaran memakai API Android langsung. Agen memastikan versi Flutter dan Dart yang terpasang sebelum mulai, lalu mengunci versinya.

### Struktur folder

```
lib/
  main.dart
  aplikasi.dart                       tema dan rute
  jembatan/
    jembatan.dart                     satu-satunya pemanggil channel
    model.dart                        model Dart dan pemetaan JSON
  bersama/
    tema.dart
    teks.dart
    komponen/
  fitur/
    alarm/                            layar_daftar_alarm, layar_ubah_alarm, kendali_alarm
    getaran/                          layar_atur_getaran, garis_waktu_getar, kendali_getaran
    berdering/                        layar_berdering, kendali_berdering
    kunci_malam/                      layar_kunci_malam, kendali_kunci_malam
    kesiapan/                         layar_kesiapan, kendali_kesiapan
    riwayat/                          layar_riwayat
uji/contoh_data.json                  contoh kontrak, dibaca uji Dart dan uji Kotlin
android/app/src/main/kotlin/.../gugah/
  AktivitasUtama.kt
  jembatan/    LayananJembatan.kt
  data/        Model.kt, PemetaJson.kt, PenyimpananGugah.kt
  jadwal/      HitungJadwal.kt, KunciMalam.kt, PenjadwalAlarm.kt, PenerimaAlarm.kt,
               PenerimaSistem.kt
  dering/      LayananDering.kt, MesinTahap.kt, PemutarNada.kt, PenggetarIrama.kt,
               PenjagaVolume.kt, NotifikasiDering.kt
  tantangan/   PembacaSensor.kt, PenghitungGoyangan.kt, PenghitungLangkah.kt,
               PendeteksiLangkah.kt
  getaran/     PembacaAudio.kt, PencariHentakan.kt, PenyusunPola.kt
  kesiapan/    PemeriksaKesiapan.kt, PanduanMerek.kt
```

Struktur ini adalah peta awal. Berkas dibuat saat kodenya memang dibutuhkan pada tahap berjalan, dan tidak ada berkas kosong sebagai cadangan.

### Aturan ketergantungan

- `HitungJadwal`, `KunciMalam`, `MesinTahap`, `PenghitungGoyangan`, `PenghitungLangkah`, `PendeteksiLangkah`, `PencariHentakan`, dan `PenyusunPola` adalah logika murni. Semuanya tidak mengimpor `android.*` dan menerima waktu sebagai parameter.
- `PendeteksiLangkah` mengubah data akselerometer menjadi kejadian langkah untuk T6. `PenghitungLangkah` menyaring kejadian langkah dari sumber mana pun, sehingga aturan anti-curang hanya ditulis satu kali.
- `LayananDering` hanya merangkai. Keputusan pindah tahap seluruhnya ada di `MesinTahap`.
- Layar memanggil kendali, kendali memanggil jembatan. Layar tidak pernah memanggil jembatan langsung.
- Antar folder fitur di Flutter tidak saling mengimpor. Yang dipakai bersama pindah ke `bersama`.
- Interface dibuat hanya saat ada dua implementasi nyata.

### Urutan saat alarm tiba

1. `setAlarmClock` memanggil `PenerimaAlarm`, yang langsung memulai `LayananDering`.
2. Layanan menampilkan notifikasi foreground, mengambil wake lock parsial, dan membaca sesi. Tipe layanannya `systemExempted`, yang [terbuka untuk aplikasi dengan izin alarm tepat](https://developer.android.com/guide/components/fg-service-types).
3. Suara dan getaran menyala. Volume jalur alarm dijaga di 100%, sedangkan kenaikan bertahap dan peredaman diatur lewat volume pemutar.
4. Notifikasi membuka `AktivitasUtama` di atas layar kunci lewat full-screen intent. Sebelum kunci pertama dibuka setelah HP menyala, langkah ini dilewati dan kemajuan tampil di notifikasi.
5. Layanan memasang alarm jaring pengaman 60 detik ke depan dan memperbaruinya selama sesi berjalan.

Langkah 1 berlaku juga setelah HP dinyalakan ulang: `PenerimaSistem` memasang alarm beberapa detik ke depan. Dengan begitu hanya ada satu pintu masuk untuk memulai dering. Pada Android 17, audio latar [gagal tanpa pesan kesalahan](https://developer.android.com/about/versions/17/changes/bg-audio) bila tidak ada layanan foreground yang sah, sehingga urutan ini tidak boleh dibalik.

## 9. Model data dan kontrak jembatan

JSON adalah kontrak antara Dart dan Kotlin, dan bentuknya sama dengan yang disimpan di berkas. Setiap bahasa punya satu berkas model: `model.dart` dan `Model.kt`. `PemetaJson` melayani penyimpanan sekaligus jembatan, jadi pemetaan di Kotlin hanya ditulis satu kali.

`uji/contoh_data.json` menjaga kedua sisi tetap cocok. Uji Dart dan uji Kotlin membaca berkas yang sama, sehingga perubahan di satu sisi saja langsung menggagalkan uji.

### Model

| Model | Isi |
| --- | --- |
| `Alarm` | id, jam, menit, hari (daftar 1 sampai 7, kosong berarti sekali pakai), label, aktif, idNada, pengaturanGetar, targetGoyangan, targetLangkah, disimpanPada |
| `PengaturanGetar` | kerapatan (1 sampai 5), kekuatan (1 sampai 3), daftar tambahan |
| `TambahanGetar` | mulaiMs, durasiMs, kekuatan, ulangTiapMs (kosong berarti sekali) |
| `Nada` | id, nama, durasiMs, bawaan |
| `Hentakan` | mulaiMs, durasiMs, kekuatan |
| `SesiDering` | idAlarm, tahap, hitungan, mulaiSesi, mulaiPutaran, putaran, cekUlangPada |
| `KeadaanDering` | sumber (DERING atau BUKA\_KUNCI), tahap, hitungan, target, sisaDetik |
| `CatatanBangun` | idAlarm, mulaiSesi, selesaiSesi, putaran, hasil (BANGUN, TIDAK\_TERBANGUN, DARURAT) |
| `HasilPeriksa` | jenis, status (TERPENUHI, BELUM, PERLU\_KONFIRMASI), wajib |

Waktu mutlak disimpan sebagai milidetik epoch. Jam alarm disimpan sebagai jam dan menit setempat. Berkas JSON memiliki angka versi agar perubahan struktur bisa dimigrasikan.

### Perintah dari Flutter ke native

| Fungsi | Hasil | Kesalahan yang mungkin |
| --- | --- | --- |
| `ambilSemuaAlarm()` | Daftar `Alarm` | DATA\_RUSAK |
| `simpanAlarm(alarm)` | `Alarm` dengan id | SESI\_AKTIF, TERKUNCI\_MALAM, SYARAT\_BELUM\_TERPENUHI |
| `hapusAlarm(id)` | Kosong | SESI\_AKTIF, TERKUNCI\_MALAM |
| `ambilSemuaNada()` | Daftar `Nada` | DATA\_RUSAK |
| `pilihNada()` | `Nada`, atau kosong saat dibatalkan | FORMAT\_TIDAK\_DIDUKUNG, RUANG\_PENUH |
| `susunPola(idNada, pengaturan)` | Daftar `Hentakan` | NADA\_TIDAK\_ADA |
| `mulaiPratinjau(idNada, pengaturan)` | Kosong | NADA\_TIDAK\_ADA, SESI\_AKTIF |
| `hentikanPratinjau()` | Kosong |  |
| `jawabCekUlang()` | Kosong | TAHAP\_TIDAK\_SESUAI |
| `pakaiJalanDarurat()` | Kosong | TAHAP\_TIDAK\_SESUAI |
| `periksaKesiapan()` | Daftar `HasilPeriksa` |  |
| `bukaPengaturan(jenis)` | Kosong | HALAMAN\_TIDAK\_ADA |
| `konfirmasiSyarat(jenis)` | Kosong |  |
| `mulaiUjiAlarm()` | Kosong | SYARAT\_BELUM\_TERPENUHI |
| `ambilRiwayat()` | Daftar `CatatanBangun` | DATA\_RUSAK |
| mulaiBukaKunci(idAlarm) | Kosong | SESI\_AKTIF, TIDAK\_TERKUNCI |
| batalkanBukaKunci() | Kosong |  |

Satu aliran event, `pantauDering()`, mengirim `KeadaanDering` setiap kali tahap atau hitungan berubah. Nilai pertamanya dikirim saat Flutter mulai mendengarkan, sehingga layar yang baru terbuka langsung benar.

Pada DATA\_RUSAK, berkas lama disimpan dengan akhiran `.rusak`, pengguna diberi tahu, dan aplikasi mulai dengan data kosong. Alarm yang hilang tidak boleh ditutup-tutupi.

## 10. Izin dan kesiapan perangkat

Kode yang benar tetap bisa gagal karena sebagian merek HP mematikan aplikasi di latar belakang. Karena itu layar Kesiapan menjadi syarat sebelum alarm bisa diaktifkan.

### Izin Android

| Izin | Untuk apa | Cara diperiksa | Saat ditolak |
| --- | --- | --- | --- |
| `USE_EXACT_ALARM` (Android 13 ke atas) dan `SCHEDULE_EXACT_ALARM` (sampai Android 12L) | Alarm tepat waktu | `canScheduleExactAlarms()` | Alarm tidak bisa diaktifkan |
| `POST_NOTIFICATIONS` | Notifikasi dering | `areNotificationsEnabled()` | Alarm tidak bisa diaktifkan |
| `USE_FULL_SCREEN_INTENT` | Layar Berdering di atas layar kunci | [`canUseFullScreenIntent()`](https://source.android.com/docs/core/permissions/fsi-limits) | Alarm tidak bisa diaktifkan |
| `ACTIVITY_RECOGNITION` | Sensor langkah | `checkSelfPermission` | Langkah dihitung dari akselerometer (T6) |
| `FOREGROUND_SERVICE` dan `FOREGROUND_SERVICE_SYSTEM_EXEMPTED` | Layanan dering | Diberikan saat pasang | Tidak berlaku |
| `RECEIVE_BOOT_COMPLETED` | Melanjutkan setelah HP menyala | Diberikan saat pasang | Tidak berlaku |
| `VIBRATE` dan `WAKE_LOCK` | Getaran dan sensor saat layar mati | Diberikan saat pasang | Tidak berlaku |
| Pengecualian optimasi baterai | Mencegah layanan dimatikan | `isIgnoringBatteryOptimizations()` | Peringatan menetap |
| Mode Jangan Ganggu | Jalur alarm tidak dibungkam | `getCurrentInterruptionFilter()` | Peringatan menetap |

Izin yang belum dikenal oleh versi Android lama dianggap terpenuhi. Redmi Note 11 [mendapat pembaruan sampai Android 13](https://m.gsmarena.com/xiaomi_redmi_note_11-11336.php), jadi pada HP acuan pemeriksaan full-screen intent selalu lolos.

### Pengaturan khusus Xiaomi

Xiaomi [tidak menyediakan API publik](https://dontkillmyapp.com/xiaomi) untuk pengaturan ini, jadi statusnya PERLU\_KONFIRMASI sampai pemilik mencentangnya. Nama menu dapat berbeda antarversi MIUI dan HyperOS.

| Pengaturan | Nilai yang benar | Akibat bila terlewat |
| --- | --- | --- |
| Mulai otomatis (Autostart) | Aktif | Alarm tidak kembali setelah HP dinyalakan ulang |
| Penghemat baterai aplikasi | Tidak ada batasan | Layanan dimatikan saat HP lama terkunci |
| Tampilkan di layar kunci | Diizinkan | Layar Berdering tidak muncul saat terkunci |
| Jendela pop-up saat berjalan di latar belakang | Diizinkan | Layar Berdering tidak terbuka sendiri |
| Kunci di recent apps | Terkunci | Pembersihan memori mematikan aplikasi |

### Pengaturan merek lain

| Merek | Pengaturan yang dipandu |
| --- | --- |
| Samsung | Masukkan Gugah ke [daftar Never sleeping apps](https://dontkillmyapp.com/samsung) |
| Vivo | Aktifkan [Autostart](https://dontkillmyapp.com/vivo) dan matikan optimasi baterai |
| Oppo dan Realme | [Izinkan aktivitas latar belakang](<https://help.biolovision.net/Keep_Background_Services_Alive_on_Android_(by_Brand)>) dan mulai otomatis |
| Merek lain, termasuk Infinix dan Tecno | Matikan optimasi baterai, izinkan mulai otomatis bila menunya ada, lalu jalankan uji alarm |

Merek dibaca dari `Build.MANUFACTURER`. Seluruh panduan tinggal dalam satu tabel di `PanduanMerek`, sehingga menambah merek cukup menambah satu baris. Halaman pengaturan yang tidak ditemukan dialihkan ke halaman info aplikasi.

### Bukti kesiapan

Centang manual belum membuktikan apa pun. Buktinya adalah K2: alarm uji harus berbunyi dalam keadaan terkunci, dan hasil itu yang menentukan status Kesiapan menjadi hijau.

## 11. Aturan kode wajib

Seluruh aturan di bagian ini wajib pada setiap pekerjaan, dari yang pertama sampai yang terakhir. Tidak ada pengecualian tanpa persetujuan eksplisit dari pemilik.

> ⚠️ THINK BEFORE CODING. REUSE BEFORE CREATING. OPTIMIZE BEFORE EXPANDING.

### Peran dan standar

Agen bekerja sebagai Principal Software Engineer dengan standar produksi: presisi, deterministik, terukur, terisolasi, mudah diuji, dan mudah dikembangkan. Clean Code, Clean Architecture, dan SOLID diterapkan secara praktis. Design pattern hanya dipakai saat alasannya bisa ditunjukkan.

Setiap keputusan teknis menimbang lima hal: biaya, kemudahan perawatan, keterbacaan, skalabilitas, dan performa. Optimasi performa didasarkan pada pengukuran.

### Tujuh aturan utama

1. **Kode bersih dan ringkas.** Pilih solusi paling sederhana yang memenuhi kebutuhan. Dilarang menambah kode berlebihan, duplikatif, tidak relevan, atau tanpa tujuan teknis yang jelas.
2. **Maksimal 300 baris per berkas.** Berkas yang mendekati batas dievaluasi dan dipisah menurut tanggung jawab. Alasan teknis untuk melebihi batas harus disetujui pemilik lebih dulu. Batas ini berlaku untuk semua kode, termasuk uji dan hasil generator. Berkas bukan kode, seperti PRD dan data JSON, tidak dibatasi.
3. **Komponen reusable.** Periksa seluruh komponen yang ada sebelum membuat yang baru. Elemen yang berulang dipusatkan dalam satu implementasi. Dilarang membuat ulang komponen yang sudah tersedia.
4. **DRY.** Logika, fungsi, validasi, dan gaya tampilan yang sama hanya punya satu sumber.
5. **Logika bisnis terjaga.** Optimasi dan refactoring tidak boleh mengubah alur, validasi, hak akses, aliran data, atau perilaku yang sudah berjalan. Tabel transisi di bagian 4 termasuk logika bisnis.
6. **Tanpa overengineering.** Dilarang membuat abstraksi, class, fungsi, konfigurasi, atau berkas tanpa kebutuhan yang nyata saat ini.
7. **Evaluasi sebelum selesai.** Periksa duplikasi, komponen yang layak dipusatkan, fungsi yang bisa disederhanakan, dan struktur yang tidak efisien. Perbaikan hanya di dalam ruang lingkup yang sudah diizinkan.

Batas baris tidak boleh dikejar dengan mengorbankan arsitektur, dan logika tidak boleh dipecah hanya agar angkanya lolos.

### Dilarang keras

| Larangan | Bentuk yang benar di proyek ini |
| --- | --- |
| Abstraksi prematur dan layer berlebihan | Layar, kendali, jembatan. Tidak ada repository, usecase, atau service locator |
| Nama ambigu seperti `data`, `proses`, `handle` | `daftarAlarm`, `hitungWaktuBerikutnya` |
| Logika bocor ke UI | Widget hanya membaca keadaan dan memanggil kendali |
| Ketergantungan erat antar layer | Arah impor mengikuti bagian 8 |
| Angka ajaib | Konstanta bernama, contohnya `targetLangkahBawaan` |
| Kesalahan yang ditelan diam-diam | Setiap `catch` menangani, mencatat, atau meneruskan |
| Operasi asinkron tanpa batas kesalahan | Kendali mengubah kegagalan menjadi keadaan layar |
| `context` dipakai setelah `await` tanpa pengecekan | Periksa `context.mounted` lebih dulu |
| Rebuild widget tidak terkendali | `ListenableBuilder` membungkus bagian terkecil yang berubah |
| Keadaan global yang bisa diubah bebas | Keadaan dimiliki satu kendali, sesi dimiliki `LayananDering` |
| `FutureBuilder` atau `StreamBuilder` bersarang | Satu keadaan bertipe sealed class per layar |

### Aturan proyek

- Agen dilarang membuat berkas markdown atau `.md`, termasuk README, catatan, dan ringkasan pekerjaan. `README.md` bawaan `flutter create` dihapus pada tahap 0.
- Nama fungsi, variabel, class, dan berkas memakai Bahasa Indonesia yang jelas, presisi, dan profesional.
- Nama yang ditentukan kerangka kerja tetap apa adanya, misalnya `build`, `initState`, `onReceive`, dan `onStartCommand`.
- Komentar berbahasa Indonesia, ringkas, dan menjelaskan maksud logika atau alasan teknis. Tidak ada komentar panjang yang teoritis.
- Tidak ada kode mati, kode yang dikomentari, atau TODO tanpa persetujuan.
- Ketergantungan baru harus disetujui pemilik, disertai alasan dan alternatif tanpa paket.
- Data alarm, riwayat, dan salinan nada tidak keluar dari HP. Aplikasi tidak meminta izin internet pada versi rilis.

### Prosedur setiap tugas

1. Baca bagian PRD yang terkait dan seluruh berkas yang akan disentuh.
2. Cari komponen dan fungsi yang bisa dipakai ulang. Sebutkan hasil pencariannya.
3. Sampaikan rencana singkat: ID kebutuhan, berkas yang berubah, dan risikonya.
4. Tulis kode dan uji untuk ID tersebut saja.
5. Jalankan pemeriksaan otomatis di bawah sampai bersih.
6. Laporkan hasil di percakapan: yang berubah, bukti uji, dan yang belum bisa diuji.

Berhenti dan tanya pemilik saat kebutuhan bertentangan, saat perilaku yang diminta tidak didukung Android, atau saat perubahan menyentuh hal di luar ruang lingkup. Dilarang menebak lalu diam.

### Pemeriksaan otomatis

```
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
(cd android && ./gradlew testDebugUnitTest lintDebug)
find lib test android/app/src -name '*.dart' -o -name '*.kt' | xargs wc -l | awk '$2 != "total" && $1 > 300'
find . -name '*.md' -not -path './build/*' -not -path './.dart_tool/*'
```

Perintah kelima tidak boleh menampilkan apa pun. Perintah keenam hanya boleh menampilkan PRD yang ditaruh sendiri oleh pemilik.

### Saat pemilik mengirim kode untuk ditinjau

1. Amati keseluruhan dan pahami konteksnya sebelum mengkritik.
2. Kelompokkan masalah menurut akar penyebabnya.
3. Jelaskan dampak setiap masalah.
4. Beri solusi, alasan teknisnya, dan contoh perbaikan bila diperlukan.

Tinjauan harus sistematis dan spesifik. Pujian tanpa kritik dan saran umum tanpa alasan tidak diterima. Hasilnya disampaikan di percakapan, bukan di berkas markdown.

## 12. Pengujian

Logika murni diuji otomatis, sedangkan ketahanan alarm hanya sah bila diuji di HP asli, dengan Redmi Note 11 milik pemilik sebagai acuan. Emulator tidak punya motor getar, sensor langkah nyata, atau pembatasan latar belakang dari merek HP.

### Uji otomatis

| Berkas logika | Kasus yang wajib ada |
| --- | --- |
| `HitungJadwal` | Alarm sekali pakai, hari berulang, lewat tengah malam, pergantian zona waktu, alarm terlewat 59 dan 61 menit |
| `MesinTahap` | Setiap baris tabel transisi, ditambah transisi terlarang yang harus ditolak |
| `PenghitungGoyangan` | Ayunan keras, getaran motor, dua puncak yang terlalu rapat |
| `PenghitungLangkah` | Jalan biasa, HP dikocok, langkah yang terlalu rapat |
| `PencariHentakan` | Ketukan buatan 120 BPM, lagu senyap, lagu bising merata |
| `PenyusunPola` | Tumpang tindih, pengulangan, jeda minimal 60 ms, daftar tambahan kosong |
| `PemetaJson` | Cocok dengan contoh\_data.json, simpan lalu baca menghasilkan data yang sama, berkas rusak, versi lama |
| Kendali Flutter | Keadaan memuat, berhasil, dan gagal untuk setiap layar |
| KunciMalam | 31 dan 30 menit sebelum alarm, lewat tengah malam, waktu perbaikan 2 menit, terbuka 2 menit setelah tantangan |
| PendeteksiLangkah | Rekaman akselerometer jalan biasa, jalan pelan, HP diam, dan HP dikocok |

### Uji di HP asli

| Skenario | Langkah | Hasil wajib |
| --- | --- | --- |
| Tidur semalam | HP terkunci minimal 6 jam tanpa disentuh | Berbunyi tepat waktu, layar Berdering muncul |
| Serangan tombol power | Tekan 10 kali saat berdering | Bunyi dan getar tetap berjalan |
| Nyalakan ulang | Matikan HP saat berdering, nyalakan, jangan buka kunci | Berbunyi lagi, langkah tetap terhitung |
| Bersihkan recent apps | Geser aplikasi dan bersihkan memori saat berdering | Berbunyi lagi paling lambat 90 detik |
| Mode senyap dan TWS | Aktifkan keduanya sebelum alarm | Suara keluar dari speaker HP |
| Telepon masuk | Telepon HP saat berdering | Alarm berhenti sementara, lalu berlanjut |
| Curang di kasur | Kocok HP sambil rebahan 30 detik | Langkah terhitung paling banyak 5 |
| Tidur lagi | Selesaikan tantangan, abaikan cek ulang | Alarm berbunyi penuh lagi |
| Nada terhapus | Hapus berkas lagu asli dari HP | Alarm tetap memakai salinannya |
| Kunci malam | Coba matikan alarm 10 menit sebelum berbunyi, lalu nyalakan ulang HP dan coba lagi | Ditolak dua kali. Terbuka setelah tantangan selesai |
| Tanpa internet | Aktifkan mode pesawat dari pemasangan sampai alarm selesai | Semua fitur bekerja |
| Merek lain | Pinjam minimal satu HP Samsung dan satu HP Oppo, Vivo, Infinix, atau Tecno. Ulangi skenario tidur semalam, tombol power, dan nyalakan ulang | Hasil sama dengan HP acuan. Merek yang belum diuji ditulis belum terbukti di layar Kesiapan |

Kecocokan versi diperiksa di emulator API 26, 29, 33, dan 36: pasang aplikasi, buat alarm, tunggu berbunyi, lalu nyalakan ulang.

Pada perangkat Android 17, jalankan juga `adb shell cmd audio set-enable-hardening enable` dan ulangi skenario pertama. Mode uji itu [lebih ketat daripada kondisi normal](https://developer.android.com/about/versions/17/changes/bg-audio), jadi kegagalannya dicatat dan dibandingkan dengan perilaku tanpa mode uji.

## 13. Tahapan kerja

Bagian paling berisiko dikerjakan paling awal, yaitu membuktikan alarm bisa bertahan di HP pemilik. Agen berhenti di setiap gerbang dan menunggu persetujuan sebelum melanjutkan.

1. **Tahap 0, bukti teknis.** Proyek khusus Android dibuat dengan `flutter create --platforms=android`. Satu alarm tetap berbunyi dan bergetar dari Kotlin, tanpa layar pengaturan. Pada tahap ini alarm dihentikan lewat adb. Agen juga mencatat versi Android, ketersediaan sensor langkah, kendali kekuatan getar, dan ukuran APK dasar dari HP acuan.
   - Gerbang: skenario tidur semalam, tombol power, dan nyalakan ulang lolos di HP pemilik.
2. **Tahap 1, alarm inti.** A1 sampai A4, B1 sampai B3, G6, pemeriksaan izin Android dari K1, model data, jembatan, layar Daftar alarm, Ubah alarm, dan Berdering sederhana. Jalan darurat menjadi satu-satunya cara menghentikan alarm sampai tahap 3.
   - Gerbang: uji `HitungJadwal` dan `PemetaJson` lolos, 10 alarm berturut-turut tepat waktu.
3. **Tahap 2, mesin getaran.** R1 sampai R5 dan layar Atur getaran.
   - Gerbang: pemilik mencoba tiga lagu miliknya dan menyetujui nilai parameter.
4. **Tahap 3, tantangan.** T1 sampai T6, G1, dan layar Berdering lengkap.
   - Gerbang: skenario curang di kasur lolos, 30 langkah terbaca 27 sampai 33.
5. **Tahap 4, penjagaan.** G2 sampai G5, G7, B4, dan B5.
   - Gerbang: seluruh uji di HP asli pada bagian 12 lolos.
6. **Tahap 5, kesiapan dan riwayat.** Sisa K1 untuk pengaturan khusus merek, K2, K3, A5, dan pembuktian L1 sampai L5.
   - Gerbang: pemasangan dari nol sampai alarm uji berhasil tanpa bantuan agen.
7. **Tahap 6, pemakaian nyata.** Dipakai 14 hari dengan alarm lain sebagai cadangan.
   - Gerbang: sasaran pada bagian 1 tercapai.

### Perintah pembuka untuk Claude Code

Salin teks ini sebagai pesan pertama setelah PRD diletakkan di folder proyek.

```
Baca seluruh PRD Gugah di folder proyek ini sebelum menulis kode apa pun.
Patuhi bagian 11 tanpa pengecualian. Bagian 4 adalah kontrak perilaku.
Kerjakan Tahap 0 saja, lalu berhenti di gerbangnya.
Sebelum menulis kode, sampaikan:
1. Versi Flutter, Dart, dan Android SDK yang terpasang.
2. Rencana berkas yang akan dibuat beserta alasannya.
3. Pertentangan atau hal yang belum jelas di PRD.
Tunggu persetujuan saya sebelum mulai.
```

## 14. Keputusan terbuka

Agen memakai nilai bawaan sampai pemilik menjawab. Fitur tambahan yang belum disetujui tidak boleh dibuat.

| No | Pertanyaan untuk pemilik | Bawaan sementara |
| --- | --- | --- |
| 1 | Apakah nada boleh berganti menjadi sirene 520 Hz setelah 2 menit tanpa gerakan? | Ya |
| 2 | Apakah alarm boleh berhenti sendiri setelah 60 menit dan dicatat gagal bangun? | Ya |

### Fitur tambahan yang layak dipertimbangkan

| Fitur | Celah yang ditutup | Rekomendasi |
| --- | --- | --- |
| Pengingat baterai pada malam hari saat daya di bawah 30% dan HP tidak diisi | HP mati sebelum alarm berbunyi | Tambahkan setelah tahap 5 |
| Pindai kode di kamar mandi | Berjalan di tempat lalu kembali ke kasur | Tunggu hasil pemakaian 14 hari |

## 15. Sumber

- [Tipe layanan foreground, Android Developers](https://developer.android.com/guide/components/fg-service-types)
- [Pembatasan audio latar Android 17, Android Developers](https://developer.android.com/about/versions/17/changes/bg-audio)
- [Mode Direct Boot, Android Developers](https://developer.android.com/privacy-and-security/direct-boot)
- [Efek getaran kustom, Android Developers](https://developer.android.com/develop/ui/views/haptics/custom-haptic-effects)
- [Penanganan getaran saat layar mati, kode DeskClock](https://gitlab.e.foundation/e/os/android_packages_apps_DeskClock/-/commit/2240c959796d1a8737a94ef3029f17d9a736491c)
- [Pengaturan latar belakang Xiaomi, Don’t kill my app](https://dontkillmyapp.com/xiaomi)
- [Thomas dan Bruck, lampu strobo dan penggetar sebagai alarm](https://vu-9.eprints-hosting.org/1685/1/strobe_lights.pdf)
- [Catatan rilis Flutter](https://docs.flutter.dev/release/whats-new)

* [Spesifikasi resmi Redmi Note 11](https://www.mi.com/global/product/redmi-note-11/specs). Daftar sensornya tidak menyebut sensor langkah, sehingga tahap 0 harus memeriksanya.
* [Riwayat Android Redmi Note 11, GSMArena](https://m.gsmarena.com/xiaomi_redmi_note_11-11336.php)
* [Pengaturan latar belakang Samsung](https://dontkillmyapp.com/samsung) dan [Vivo](https://dontkillmyapp.com/vivo)
* [Pengaturan latar belakang Oppo dan Realme](<https://help.biolovision.net/Keep_Background_Services_Alive_on_Android_(by_Brand)>)
