<div align="center">
  <img src="assets/logo/logo_gugah.png" alt="Logo Gugah" width="140" />

  # Gugah

  **Alarm getar Android ringan tanpa server untuk orang yang susah bangun.**

  ![Platform](https://img.shields.io/badge/Platform-Android%208.0%2B%20(API%2026--36)-131416?style=flat-square&logo=android&logoColor=F0EFEA)
  ![Flutter](https://img.shields.io/badge/Flutter-3.38.9%20%7C%20Dart%203.10.8-131416?style=flat-square&logo=flutter&logoColor=F0EFEA)
  ![Kotlin](https://img.shields.io/badge/Native-Kotlin%20%2B%20Coroutines-131416?style=flat-square&logo=kotlin&logoColor=F0EFEA)
  ![Offline](https://img.shields.io/badge/Mode-100%25%20Offline%20%7C%20Tanpa%20Server-D94A2B?style=flat-square)
</div>

---

> **Gugah** *(bahasa Jawa)* berarti **membangunkan**.

## Permasalahan

Bagi orang yang tidurnya pulas atau susah bangun, alarm bawaan ponsel hampir selalu gagal karena terlalu mudah dikalahkan dalam keadaan setengah sadar:

- **Satu sentuhan langsung mati atau *snooze*** — jari mematikan alarm secara refleks, lalu pemiliknya langsung tertidur lagi tanpa sadar.
- **Celah tombol fisik** — menekan tombol *volume* mengecilkan suara, menekan tombol *power* membersihkan getaran di Android, bahkan *restart* HP langsung membatalkan alarm yang sedang berbunyi.
- **Mematikan alarm lebih awal** — terbangun 10–20 menit sebelum jadwal, mematikan alarm, lalu tidur lagi sampai kesiangan.
- **Hanya mengandalkan bunyi atau getaran datar** — getaran monoton cepat diabaikan otak, sementara bunyi pelan saat mode senyap atau TWS terhubung sering tidak terdengar.
- **Aplikasi berat & dimatikan sistem** — banyak aplikasi alarm penuh iklan, butuh akun/internet, dan diam-diam dimatikan oleh penghemat baterai pabrikan Android.

## Apa yang Dilakukan Gugah

**Gugah** menutup seluruh celah tersebut dengan memadukan **getaran menghentak berirama**, **tantangan fisik wajib**, **cek ulang pasca-bangun**, dan **penjagaan sistem di level native Android** — semuanya berjalan **100% lokal di HP tanpa server, tanpa akun, dan tanpa iklan**.

### 1. Getaran Menghentak Mengikuti Irama & Suara Wajib
- **Selaras dengan ketukan nada**: Lagu atau nada dering dianalisis secara lokal untuk menghasilkan pola getaran yang menghentak sesuai irama (bukan getaran datar), ditambah opsi getaran kustom buatan pemilik dengan pengaturan kerapatan (5 tingkat) dan kekuatan (3 tingkat).
- **Suara selalu mendampingi getaran**: Diputar langsung di jalur alarm (`USAGE_ALARM`) melalui speaker HP meskipun mode senyap aktif atau TWS terhubung. Volume naik bertahap dari 30% ke 100% lalu dijaga agar tombol volume tidak bisa membungkamnya.
- **8 nada bawaan siap pakai**: `Gugah`, `Fajar`, `Gamelan`, `Genderang`, `Lonceng`, `Arkade`, `Klakson`, dan `Sirene` (serta dukungan memilih berkas audio lokal).
- **Sirene cadangan 520 Hz**: Jika tidak ada gerakan sah selama 2 menit, nada otomatis berganti ke sirene gelombang kotak 520 Hz dengan pola getar maksimum sampai pengguna mulai bergerak.

### 2. Tantangan Fisik Tanpa *Snooze*
Tidak ada tombol *snooze* maupun tombol matikan biasa di layar ataupun notifikasi. Satu sesi alarm menuntut dua aksi fisik berurutan:
1. **Goyangkan HP (20 goyangan kuat)** — dibaca dari akselerometer; HP yang sekadar bergetar di atas meja dihitung `0`.
2. **Berjalan turun dari kasur (30 langkah sah)** — memanfaatkan sensor langkah (`TYPE_STEP_DETECTOR`) dengan cadangan akselerometer serta penyaring anti-curang agar mengocok HP sambil rebahan tidak dihitung sebagai langkah. Selama berjalan, getaran dijeda dan suara diturunkan ke 50% agar langkah langsung terasa sebagai *feedback* positif.

### 3. Cek Ulang 5 Menit Setelah Berhenti
Selesai berjalan bukan berarti bebas langsung tidur lagi:
- Setelah 30 langkah selesai, alarm masuk **Jeda Cek** (senyap 5 menit).
- Setelah 5 menit, muncul layar **Cek Ulang** selama 60 detik. Pengguna harus **menahan tombol "Saya sudah bangun" selama 3 detik**.
- Jika tidak dijawab dalam 60 detik, alarm **berbunyi penuh dari awal lagi**.

### 4. Penjagaan Anti-Kabur & Ketahanan Sistem
| Celah yang Sering Terjadi | Penanganan Gugah |
| --- | --- |
| Tombol *power* ditekan | Layanan memantau `ACTION_SCREEN_OFF` dan menyalakan ulang getaran dalam 1 detik |
| Tombol *volume* diturunkan | Volume jalur alarm dikembalikan ke 100% secara otomatis |
| HP dimatikan / *restart* saat berdering | Sesi disimpan secara atomik di *Device Protected Storage* dan otomatis berbunyi lagi setelah menyala, termasuk sebelum kunci layar dibuka (*Direct Boot*) |
| Aplikasi digeser dari *recent apps* | Alarm jaring pengaman tiap 60 detik membangunkan layanan kembali |
| Mematikan alarm sebelum bunyi | **Kunci Malam** mengunci alarm mulai 30 menit sebelum jadwal; membukanya butuh tantangan yang sama |
| Kondisi darurat nyata (cedera / di tempat umum) | **Jalan Darurat**: tahan tombol 60 detik penuh tanpa lepas (dicatat di riwayat) |

### 5. Dirancang untuk Mata yang Baru Terbuka
- **Tema gelap tunggal** dengan kontras tinggi (≥ 4,5:1), bidang sentuh besar (≥ 56 dp), dan tampilan kaca gelap (*liquid glass shader*).
- Layar **Berdering** hanya menampilkan perintah singkat maksimal 4 kata dan angka kemajuan besar agar langsung terbaca saat baru membuka mata.
- **Ringan dan terukur**: tanpa plugin Flutter pihak ketiga, tanpa izin `INTERNET` pada rilis, dan target ukuran APK rilis `arm64-v8a` maksimal **15 MB**.

---

## Alur Satu Sesi Alarm

```mermaid
flowchart LR
    A["Terjadwal · Menunggu waktu alarm"] --> B["Goyang · Bunyi & getar penuh"]
    B -->|"20 goyangan sah"| C["Langkah · Turun dari kasur & berjalan"]
    C -->|"30 langkah sah"| D["Jeda Cek · Senyap 5 menit"]
    D -->|"5 menit berlalu"| E["Cek Ulang · Masih bangun?"]
    E -->|"Tahan tombol 3 detik"| F["Selesai · Dicatat BANGUN"]
    E -->|"60 detik tanpa jawaban"| B
```

> Selain jalur normal di atas, sesi dapat berakhir lewat **Jalan Darurat** (tahan 60 detik → dicatat `DARURAT`) atau batas bunyi 60 menit per putaran (dicatat `TIDAK_TERBANGUN`). Jika proses mati atau HP dinyalakan ulang, tahap aktif dilanjutkan dari sesi tersimpan.

---

## Arsitektur Teknis

Seluruh komponen yang harus tetap hidup saat aplikasi tertutup ditulis di **Kotlin native**, sedangkan **Flutter** bertugas menampilkan antarmuka dan mengirim perintah lewat `MethodChannel` serta `EventChannel` bawaan dengan kontrak JSON bersama (`uji/contoh_data.json`).

```text
├── assets/logo/                        # Logo final Gugah (SVG & PNG 1024x1024)
├── shaders/kaca.frag                   # Fragment shader latar & permukaan kaca gelap
├── uji/contoh_data.json                # Kontrak JSON bersama untuk uji Dart & Kotlin
├── lib/                                # Antarmuka Flutter (tanpa plugin pihak ketiga)
│   ├── main.dart & aplikasi.dart       # Entry point, tema, dan overlay layar berdering
│   ├── jembatan/                       # Pemanggil channel & model Dart
│   ├── bersama/                        # Tema, teks Bahasa Indonesia, transisi, kaca, komponen
│   └── fitur/
│       ├── alarm/                      # Daftar alarm, ubah alarm, pilih nada, pemilih jam/hari
│       └── berdering/                  # Layar & kendali saat alarm berbunyi
├── test/                               # Uji model, teks, kendali, dan widget Flutter
└── android/app/src/main/
    ├── res/raw/                        # 8 nada dering bawaan (.ogg)
    └── kotlin/id/gugah/
        ├── AktivitasUtama.kt           # Activity dengan showWhenLocked & turnScreenOn
        ├── jembatan/                   # LayananJembatan (MethodChannel & EventChannel)
        ├── data/                       # Model, PemetaJson, BerkasJson (AtomicFile), KoleksiNada
        ├── jadwal/                     # HitungJadwal, PenjadwalAlarm, PenerimaAlarm & Sistem
        ├── dering/                     # LayananDering (systemExempted), MesinTahap, PemutarNada,
        │                               # PenggetarIrama, PenjagaVolume, NotifikasiDering
        └── kesiapan/                   # PemeriksaKesiapan izin Android
```

---

## Status Pengembangan

Pengembangan mengikuti tahapan kerja pada [PRD Gugah](PRD%20Gugah%2C%20alarm%20getar%20untuk%20orang%20susah%20bangun/PRD%20GUGAH.md) secara bertahap dan teruji di perangkat Android asli (acuan uji: **Redmi Note 11**):

- [x] **Tahap 0 — Bukti teknis**: Proyek Android native Kotlin + Flutter, layanan foreground `systemExempted`, *Direct Boot*, ketahanan tombol power dan restart.
- [x] **Tahap 1 — Alarm inti & UI**: Manajemen alarm, penjadwalan `AlarmManager.setAlarmClock`, koleksi 8 nada bawaan, `MesinTahap`, `PenjagaVolume`, `LayananJembatan`, pemeriksaan izin, layar Daftar Alarm, Ubah Alarm, Pilih Nada, Layar Berdering dengan Jalan Darurat, serta uji otomatis Dart & Kotlin.
- [ ] **Tahap 2 — Mesin getaran**: Analisis audio (`MediaExtractor` / `MediaCodec`) menjadi hentakan berirama + layar Atur Getaran & pratinjau.
- [ ] **Tahap 3 — Tantangan fisik**: Penghitung goyangan akselerometer, penghitung langkah anti-curang, dan layar Berdering lengkap.
- [ ] **Tahap 4 — Penjagaan penuh**: Kunci Malam 30 menit, cek ulang 5 menit, sirene cadangan 520 Hz, dan penanganan panggilan masuk.
- [ ] **Tahap 5 — Kesiapan & riwayat**: Panduan pengaturan khusus merek HP (Xiaomi, Samsung, Vivo, Oppo/Realme), uji alarm 60 detik terkunci, dan layar Riwayat 90 sesi.
- [ ] **Tahap 6 — Pemakaian nyata**: Uji harian 14 hari di perangkat asli.

---

## Menjalankan & Menguji Proyek

### Prasyarat
- **Flutter SDK** `3.38.9+` (Dart `^3.10.8`)
- **Android SDK** (min API 26, target API 36) & **JDK 17**
- Perangkat Android asli (disarankan untuk menguji motor getar, sensor gerak, dan pembatasan latar belakang OEM)

### Perintah Pengembangan

```bash
# 1. Pasang dependensi
flutter pub get

# 2. Jalankan aplikasi di perangkat Android terhubung
flutter run

# 3. Pemeriksaan format, analisis statis, dan uji Flutter
dart format --set-exit-if-changed lib test
flutter analyze
flutter test

# 4. Uji unit & lint native Android (Kotlin)
cd android && ./gradlew testDebugUnitTest lintDebug

# 5. Bangun APK rilis ringan per ABI (arm64-v8a)
flutter build apk --split-per-abi
```

---

## Kredit Lagu

APK pribadi pengembang memuat potongan pendek dari lagu-lagu berikut sebagai nada alarm. Berkas audionya **tidak disertakan di repositori ini** karena hak ciptanya milik artis dan label masing-masing. Tanpa berkas itu, aplikasi tetap bisa dibangun dan berjalan dengan delapan nada bawaan buatan sendiri, dan pengguna bisa memilih lagu dari HP-nya.

| Nada di Gugah | Lagu dan artis | Sumber |
| --- | --- | --- |
| Alarm Phonk | ALARM PHONK, ALL | [YouTube](https://www.youtube.com/watch?v=1RDyvrrUuDM) |
| Alquimia | MONTAGEM ALQUIMIA, h6itam, n7san7os, Mc Menor Do Alvorada | [YouTube](https://www.youtube.com/watch?v=zHm8GFK0m-E) |
| Aura | AURA, Ogryzek | [YouTube](https://www.youtube.com/watch?v=AYeLloU1qjI) |
| Bandido | Montagem Bandido, Jmilton, Itamar MC | [YouTube](https://www.youtube.com/watch?v=ch0IJIonmhQ) |
| Next | NEXT!, NCTS | [YouTube](https://www.youtube.com/watch?v=igs149KCTgA) |
| Powerful | Powerful, KxngDxrk | [YouTube](https://www.youtube.com/watch?v=X9opiSvx_30) |
| Triumph | TRIUMPH (Sped Up), FanEOne, grass flower, GANG | [YouTube](https://www.youtube.com/watch?v=HC9pbghkGR4) |
| X-Cool | X-COOL!, tienanh109, HDN, MC K3 | [YouTube](https://www.youtube.com/watch?v=YY2BjQ7wv-o), [versi potongan](https://www.youtube.com/watch?v=iS7eWXXo4L0) |
| Xonada | MONTAGEM XONADA, MXZI, DJ Samir, DJ Javi26 | [YouTube](https://www.youtube.com/watch?v=pUklUX8ITeo) |

---

## Dokumentasi Rujukan

Spesifikasi lengkap keputusan produk, tabel transisi `MesinTahap`, parameter mesin getaran, kontrak jembatan, serta skenario pengujian perangkat asli terdokumentasi di [PRD Gugah](PRD%20Gugah%2C%20alarm%20getar%20untuk%20orang%20susah%20bangun/PRD%20GUGAH.md).
