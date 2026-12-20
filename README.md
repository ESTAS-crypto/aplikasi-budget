# Putar Jajan

Aplikasi Android penentu budget saat ngedate dengan sistem multi-tema dinamis untuk **10 tema lengkap**: **Pasar Malam** (*Neo-Brutalist Playful*, default), **Kucing Manis** (pastel lembut + maskot **Mochi**), **Warung Senja** (hangat + maskot **Bu Mangkok**), **Pantai Santai** (gradien langit-pasir + maskot **Kepi**), **Arcade Retro** (gaya pixel + maskot **Koin Pixel**), **Batik Sogan** (klasik tenang + maskot **Si Kendi**), **Sawah Teduh** (hijau asri + maskot **Si Caping**), **Langit Candi** (senja lila + maskot **Si Lentera**), **Sakura Pink** (kawaii + maskot **Hana-chan**), dan **Samurai Kumo** (sumi noir + maskot **Si Kabuto**).

Dibuat dari nol (*from scratch*) tanpa emoji dan tanpa ikon bawaan Material/Cupertino/FontAwesome di seluruh berkas `lib/` — **100% ikon, ilustrasi, logo, maskot, pointer, dan konfeti digambar secara presisi menggunakan `CustomPainter` dan `Path`**.

---

## Design System & Token Multi-Tema

Seluruh token visual dipusatkan dalam [`PutarTheme`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/putar_theme.dart) (`ThemeExtension<PutarTheme>`).

### 1. Tema Default: Pasar Malam (`pasar_malam`)
- **Ink**: `#22163A` (teks utama, border 3px, bayangan keras tanpa blur offset `(4, 4)` dan `(6, 6)` untuk kartu hero)
- **Krim**: `#FFF3D6` (latar belakang utama aplikasi)
- **Surface**: `#FFFFFF` (permukaan kartu, dialog, modal bottom sheet)
- **8 Warna Irisan Roda, Permainan & Aksen**:
  1. **Tomat** `#FF6B5A` (aksen utama / tombol / pointer)
  2. **Jeruk** `#FF9F1C` (aksen kartu / status)
  3. **Matahari** `#FFD23F` (highlight / kartu hero / tab aktif)
  4. **Mint** `#3DDBB0` (aman / lolos budget / irisan target)
  5. **Langit** `#6FB1FF` (kartu permainan Dadu)
  6. **Lavender** `#B8A4FF` (chip tanggal / kartu amplop)
  7. **Permen** `#FF8FC0` (kartu permainan Kapsul)
  8. **Lemon** `#B8E986` (aksen highlight teks / irisan roda)
- **Font**: `Bricolage Grotesque` (`400`, `500`, `700`, `800`) di-bundle lokal di `assets/fonts/`.
- **Geometri**: Radius kartu `22.0`, garis border `3.0`, efek tekan tombol mengikuti `Offset(4, 4)`.

### 2. Tema Kedua: Kucing Manis (`kucing_manis` / `km`)
- **Ink**: `#3A2E4F`, **Latar**: `#FFF0F5`, **Surface**: `#FFFFFF`, **Text Secondary**: `#6E5C86`, **Text Disabled**: `#74648C`
- **8 Warna Roda Berurutan**:
  1. **Sakura** `#FF8FB1`
  2. **Persik** `#FFB997`
  3. **Mentega** `#FFE27A`
  4. **Mint** `#9BE8D0`
  5. **Langit** `#A8D8FF`
  6. **Lavender** `#CDB4FF`
  7. **Permen** `#FFC8DD`
  8. **Pistachio** `#C8F0A8`
- **Palet Maskot Mochi**: `mascotFur` `#FFB066`, `mascotEarPink` `#FF8FB1`, `mascotBlush` `#FF9FB8`, `mascotNose` `#FF7A9C`, `mascotBell` `#FFD23F`, `mascotMuzzle` `#FFF3E0`.
- **Font**: `Fredoka` (`400`, `500`, `600`, `700`, lisensi OFL di `assets/fonts/`).
- **Geometri**: Radius kartu `26.0`, radius kartu kecil `22.0`, radius tombol `26.0`, bayangan keras bawah `Offset(0, 5)` tanpa blur, dan efek tekan tombol `Offset(0, 5)`.

### 3. Tema Ketiga: Warung Senja (`warung_senja` / `sn`)
- **Ink**: `#3A1F14`, **Latar**: `#FFE8CF`, **Surface**: `#FFF9F0`, **Text Secondary**: `#7A5646`, **Text Disabled**: `#7A5646`
- **8 Warna Roda Berurutan**: `#E86E4B` (Cabai), `#F4A63A` (Jingga), `#FFC857` (Kunyit), `#8FBF6A` (Daun), `#59A5B3` (Laut), `#C08BB0` (Terong), `#F7B7A3` (Persik), `#D9E37E` (Selada).
- **Maskot & Unsur Khas**: **Bu Mangkok** (`mascotFur` `#F4A63A`, `mascotNose` `#E86E4B`), awning bergaris 22dp di atas layar, 20 lampu bohlam pada bingkai roda, pointer cabai merah, kartu berjahit putus-putus (`dashedInnerStitch`), pola batik halus latar, serpih cabai, serta stempel `LUNAS` / `BELUM LUNAS` (`-8°`).
- **Font**: `Nunito` (`400`–`800` lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `20.0`, kartu kecil `16.0`, pil `29.0`, bayangan keras `Offset(4, 4)`.

### 4. Tema Keempat: Pantai Santai (`pantai_santai` / `pt`)
- **Ink**: `#0F2E4D`, **Latar Gradien**: `#E6F6FB` → `#D2F0F8` → `#F9EBCB`, **Surface**: `#FFFFFF`, **Text Secondary**: `#4A6C8C`
- **8 Warna Roda Berurutan**: `#FF7A66` (Karang), `#FFA44D` (Jingga), `#FFD166` (Mentari), `#5FD0B5` (Air Laut), `#4DA3FF` (Samudra), `#A99CFF` (Lavender), `#FF9EB5` (Bunga Laut), `#B5E36B` (Rumput Laut).
- **Maskot & Unsur Khas**: **Kepi** si kepiting (`HappyStarfishPainter` untuk perayaan hasil lolos), ombak biru 12dp di atas layar, roda berbingkai ban pelampung, pointer bintang laut, dan gelembung pantai naik ke atas (`BeachBubblesField`).
- **Font**: `Quicksand` (`400`–`700` lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `28.0`, kartu kecil `24.0`, bayangan keras bawah `Offset(0, 5)`.

### 5. Tema Kelima: Arcade Retro (`arcade_retro` / `ar`)
- **Ink**: `#1B1B3A`, **Latar**: `#EAF4D3`, **Surface**: `#FFFFFF`, **Text Secondary**: `#4F5B7A`
- **8 Warna Roda Berurutan**: `#FF5252`, `#FF9500`, `#FFD400`, `#00D084`, `#3D8BFF`, `#9B6BFF`, `#FF5FA2`, `#8CE600`.
- **Maskot & Unsur Khas**: **Koin Pixel** 12×12 (`crispEdges`), bar HUD gelap `1UP 000200` / `HI 212000` + 3 nyawa pixel (19dp), overlay scanline tipis (`PutarScanlineOverlay`), bingkai mesin arcade berbaut, pointer panah pixel, progress bar berblok, kartu berbingkai ganda, pola kisi 20dp, konfeti pixel, teks `STAGE CLEAR!` / `GAME OVER` / `INSERT COIN` berkedip.
- **Font**: `PixelifySans` (`400`–`700` lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `4.0`, kartu kecil `2.0`, pil `4.0`, bayangan keras `Offset(4, 4)`.

### 6. Tema Keenam: Batik Sogan (`batik_sogan` / `bk`)
- **Ink**: `#3B2A1E`, **Latar**: `#F3E3C3`, **Surface**: `#FBF3E2`, **Text Secondary**: `#7A5A3C`
- **8 Warna Roda Berurutan**: `#D38262` (Merah), `#D9A441` (Jingga), `#E8C766` (Kuning), `#9DB08A` (Hijau), `#7F9DB5` (Biru), `#B592A6` (Ungu), `#E0B09A` (Pink), `#C9CC8A` (Lemon).
- **Maskot & Unsur Khas**: **Si Kendi** (kendi air bercorak titik emas), hiasan pita kawung emas di atas pita cokelat tua (22dp), pola latar kawung halus, roda bercincin manik kerucut berselang emas/cokelat, pointer canting, kartu berbingkai titik emas (`goldDottedFrame`), stempel hasil `CUKUP` / `PELAN-PELAN`, perayaan berlian emas berputar jatuh.
- **Font**: `Lora` (OFL, lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `14.0`, pil `99.0`, bayangan keras `Offset(3, 3)`.

### 7. Tema Ketujuh: Sawah Teduh (`sawah_teduh` / `sw`)
- **Ink**: `#1F3B2A`, **Latar**: `#E9F2DC`, **Surface**: `#F8FCF1`, **Text Secondary**: `#52705A`
- **8 Warna Roda Berurutan**: `#E0886F`, `#E3A24A`, `#F0D065`, `#7DBB74`, `#6FA8A0`, `#B79CC4`, `#E8A9A0`, `#B8D85F`.
- **Maskot & Unsur Khas**: **Si Caping** (caping anyaman berwajah dengan batang padi), hiasan bukit sawah berlapis hijau (26dp), latar gradien kabut hijau, roda dalam tampah anyaman, pointer butir padi, stempel `PANEN` / `TANAM LAGI`, perayaan bulir padi jatuh.
- **Font**: `Mulish` (OFL, lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `22.0`, pil `99.0`, bayangan bawah `Offset(0, 5)`.

### 8. Tema Kedelapan: Langit Candi (`langit_candi` / `lc`)
- **Ink**: `#2C2A4E`, **Latar**: `#E8E3F3`, **Surface**: `#F8F5FD`, **Text Secondary**: `#585580`
- **8 Warna Roda Berurutan**: `#F28F7B`, `#F6B26B`, `#F7D774`, `#8FCDB4`, `#8FB0E8`, `#B9A2E3`, `#F2A6C4`, `#C5DE8A`.
- **Maskot & Unsur Khas**: **Si Lentera** (lentera bercahaya, redup saat sedih), hiasan siluet stupa dan bintang di atas pita lila (26dp), latar gradien senja berbintang halus, roda dikelilingi 16 kubah stupa bercahaya, pointer tetes api, stempel `TENANG` / `BESOK LAGI`, perayaan kunang-kunang naik.
- **Font**: `Crimson Pro` (OFL, lokal di `assets/fonts/`).
- **Geometri**: Radius kartu `18.0`, pil `99.0`, bayangan bawah `Offset(0, 5)`.

### 9. Tema Kesembilan: Sakura Pink (`sakura_pink` / `sk`)
- **Ink**: `#5E2745`, **Latar**: `#FFE8F1`, **Surface**: `#FFFDFE`, **Text Secondary**: `#8A4A68`
- **Palet Roda**: `#FF6FA0` (Sakura), Persik, Lemon, Matcha, Langit, Wisteria, Kelopak, Daun.
- **Maskot & Unsur Khas**: **Hana-chan** (lima kelopak bulat berkilau dengan wajah krem), hiasan ranting sakura 6 bunga (30dp), lapisan kelopak melayang + kilau berkedip di belakang konten, roda bercincin merah muda dengan 16 bunga sakura, pointer kelopak mengilap, kartu & tombol bergaya permen (`candyGloss`), stempel `YATTA!` / `GANBATTE`, perayaan kelopak sakura berputar jatuh.
- **Font**: `M PLUS Rounded 1c` (`500`/`700`/`800`, OFL lokal).
- **Geometri**: Radius kartu `28.0`, pil `99.0`, kilau + bayangan bawah + cahaya merah muda lembut.

### 10. Tema Kesepuluh: Samurai Kumo (`samurai_kumo` / `sm`)
- **Mode Gelap**: **Latar**: `#0D0E11` (sumi), **Surface**: `#17191E`, **Teks/Garis**: `#F2EFE6` (washi), **Text Secondary**: `#A9A79E`, merah hinomaru `#E0243B`, emas tsuba `#C9A24B`.
- **Aturan Kontras**: `PutarTheme.textOn(Color bg)` memilih teks gelap `#0D0E11` di atas latar terang/aksen dan washi di atas latar gelap; label irisan roda selalu gelap.
- **Maskot & Unsur Khas**: **Si Kabuto** (helm hitam berpinggiran putih, pita merah, tanduk bulan sabit emas), watermark kanji raksasa samar (6%, miring -8°) per layar, lingkaran merah samar di sudut, pola seigaiha halus, hiasan pita hitam awan + matahari merah (26dp), roda gaya taiko dengan 20 paku putih, pointer katana, kartu bergaris 3dp dengan bayangan merah keras, stempel hanko merah `LOLOS` / `SABAR`, perayaan awan putih-merah melayang.
- **Font**: `Zen Kaku Gothic New` (`500`/`700`/`900`) + `Shippori Mincho` (`800`) untuk kanji, keduanya OFL lokal.
- **Geometri**: Radius kartu `3.0`, pil `4.0`, gaya `samuraiHard`.

> **Keluarga Bk/Sw/Lc** memakai `motionScale = 1.2` (animasi lebih lembut & lambat, haptik ringan) serta copy hasil Lewat yang menenangkan dengan maskot sedih. **Sakura Pink** dan **Samurai Kumo** memiliki paket suara sendiri dan mendukung musik latar (`bgm.wav`); kelima tema baru memakai himpunan kunci copy yang sama dengan tema lain (`PutarCopyKeys.requiredKeys`).

---

## 14 Layar Inti Solo Sesuai Desain & Spesifikasi

1. **Layar 10: Splash Screen** ([`splash_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/splash/splash_screen.dart)):
   - Timeline animasi dengan pemutaran jingle via [`SoundService`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/utils/sound_service.dart).
   - Pada tema Pasar Malam: sinar matahari bergantian & putaran roda mendarat di irisan Mint di bawah pointer jam 12.
   - Pada tema Kucing Manis: `MochiPainter` animasi pembuka, lonceng, partikel hati, jejak telapak, dan suara `meow`.
   - Mendukung aksesibilitas `MediaQuery.disableAnimations`.

2. **Layar 06: Onboarding** ([`onboarding_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/onboarding/onboarding_screen.dart)):
   - 4 koin warna-warni mengorbit logo aplikasi dengan tombol "Mulai putar" yang menyimpan status onboarding ke `SharedPreferences`.

3. **Layar 11: Pilih Permainan / Games Hub** ([`games_hub_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/games_hub_screen.dart)):
   - Hero card "Roda Putar" dengan mini rotating wheel dan lencana "Favorit".
   - Grid 2x2 permainan: **Kocok Dadu**, **Gacha Kapsul**, **Pilih Amplop**, dan **Lempar Koin**.
   - Tombol "Acak aja, serahkan ke aplikasi" serta akses header ke Pengaturan.

4. **Layar 01: Putar Roda** ([`wheel_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/wheel_screen.dart)):
   - Roda CustomPainter border tebal dengan pointer jam 12 (`WheelEarPainter` + `PawPainter` saat tema Kucing Manis).
   - Algoritma putar acak (`Random.secure`), `SoundService.playWheelTick` per irisan tanpa pengulangan suara berturut-turut, dan gesture putar manual.

5. **Layar 12: Kocok Dadu** ([`dice_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/dice_screen.dart)):
   - Animasi jatuh dan pantulan dadu `CustomPainter`, pilihan jumlah dadu (1–3) dan kelipatan preset atau input bebas.

6. **Layar 13: Gacha Kapsul** ([`capsule_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/capsule_screen.dart)):
   - Kubah transparan dengan kapsul berguncang, putaran tuas knob, dan kapsul jatuh membuka nominal budget.

7. **Layar 14: Pilih Amplop** ([`envelope_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/envelope_screen.dart)):
   - 3 amplop berdampingan dengan animasi shuffle acak dan animasi membuka amplop terpilih.

8. **Layar 07: Editor Isi / Pool Editor** ([`custom_wheel_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/custom_wheel_screen.dart)):
   - Digunakan untuk menyesuaikan slot Roda, Kapsul, dan Amplop (2–12 slot, validasi Rp1.000 – Rp10.000.000, format titik ribuan otomatis).

9. **Layar 02: Lagi Ngedate / Catatan** ([`active_date_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/date/active_date_screen.dart)):
   - Hero card progress bar dengan indikator status dinamis (`< 70%` aman, `70% - 90%` waspada, `> 90%` bahaya), bottom sheet catat jajan, serta maskot Mochi yang mengintip saat tema Kucing Manis aktif.

10. **Layar 03: Notifikasi Dalam Aplikasi** ([`in_app_toast.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/widgets/in_app_toast.dart), [`in_app_banner.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/group/widgets/in_app_banner.dart)):
    - Banner peringatan 80%, dialog konfirmasi overbudget ("Catat tetap" / "Hapus item"), dan toast melayang kustom tanpa library eksternal.

11. **Layar 04: Hasil Akhir** ([`date_result_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/date/date_result_screen.dart)):
    - Tampilan Lolos (konfeti/hati berjatuhan + stempel centang + selebrasi) vs Lewat (stempel peringatan + Mochi sedih pada tema Kucing Manis) dan tombol bagikan hasil.

12. **Layar 08: Riwayat Date** ([`history_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/history/history_screen.dart)):
    - Kartu streak mingguan, diagram batang 7 hari responsif, dan riwayat sesi date dengan chip Lolos/Lewat.

13. **Layar 05: Sistem Brand & Desain** ([`brand_system_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/brand_system_screen.dart)):
    - Katalog swatch palet aktif, ikon navigasi bertema, logo, dan tampilan maskot saat aktif.

14. **Layar 09: Notifikasi Sistem Android** ([`notification_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/notifications/notification_service.dart)):
    - Ongoing notification sisa budget, peringatan 80% dengan aksi langsung, serta pengingat mingguan Jumat 18:00 WIB dengan channel terpisah per tema.

---

## Suara Custom & Pengaturan Audio

### 1. Lima Paket Audio per Tema
- **Pasar Malam (`assets/audio/pasar_malam/`)**: 23 file WAV efek suara standar (kalimba/marimba). Dipakai juga oleh **Warung Senja**, **Pantai Santai**, **Arcade Retro**, **Batik Sogan**, **Sawah Teduh**, dan **Langit Candi**.
- **Kucing Manis (`assets/audio/kucing/`)**: 27 file WAV lengkap:
  - 23 efek permainan & UI (`capsule_crank.wav`, `capsule_drop.wav`, `capsule_open.wav`, `coin_double.wav`, `coin_flip.wav`, `coin_halve.wav`, `coin_land.wav`, `coin_record.wav`, `dice_land.wav`, `dice_roll.wav`, `envelope_open.wav`, `envelope_shuffle.wav`, `notif_reminder.wav`, `notif_warning.wav`, `over_budget.wav`, `splash_jingle.wav`, `ui_tap.wav`, `wheel_land.wav`, `wheel_spin.wav`, `wheel_tick_1.wav`, `wheel_tick_2.wav`, `wheel_tick_3.wav`, `win_lolos.wav`).
  - 4 efek khusus maskot (`meow_1.wav`, `meow_2.wav`, `meow_3.wav`, `purr.wav`).
- **Sakura Pink (`assets/audio/sakura/`)**: 25 file WAV — 23 efek (koto hirajoshi, lonceng angin) + `furin.wav` untuk ketuk Hana-chan + `bgm.wav` loop 32 detik mulus.
- **Samurai Kumo (`assets/audio/samurai/`)**: 25 file WAV — 23 efek (taiko, shamisen, shakuhachi) + `gong.wav` untuk ketuk Si Kabuto + `bgm.wav` loop 32 detik mulus.
- File WAV dipakai apa adanya (tidak disintesis ulang). Seluruh efek memakai enum `Sfx` (23 nilai); BGM dikelola terpisah sebagai `Sfx.bgm` (`BgmSfxSpec`).
- Ketuk maskot: Mochi → `meow_1/2/3`, Hana-chan → `furin.wav`, Si Kabuto → `gong.wav`, maskot lain → `ui_tap`. Dibatasi satu suara per 600ms.

### 2. Musik Latar (BGM)
- Pemutar loop terpisah dari efek suara (`PlayerMode.mediaPlayer`, `ReleaseMode.loop`, `AudioContextAndroid` musik + `usageType: media` + fokus gain).
- Mulai **setelah splash**, hanya bila sakelar **Musik latar** menyala (default mati) dan **Suara** menyala, tema memiliki `bgm.wav`, aplikasi di latar depan, dan tidak ada media lain (`AudioManager.isMusicActive` via MethodChannel `com.putarjajan.putar_jajan/audio_manager`).
- Volume **25%** dari volume efek, fade-in **800ms**; turun (*duck*) ke **40%** selama **1,5 detik** saat `win_lolos`/`over_budget` berbunyi.
- Berhenti saat aplikasi ke latar/panggilan masuk (`WidgetsBindingObserver`), ganti tema/paket suara, atau sakelar dimatikan; pemutar di-dispose saat ganti paket.

### 3. Pengaturan Audio & Getaran
- Terintegrasi via Riverpod (`soundSettingsProvider` di [`sound_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/utils/sound_service.dart)) dengan penyimpanan persisten di `SharedPreferences`:
  - Sakelar **Suara (SFX)**
  - Sakelar **Getaran (Haptik)**
  - Slider **Volume Master** (`0%` – `100%`)
  - Sakelar **Musik latar** (`pj_bgm_enabled`, default mati) — hanya tampil untuk tema yang memiliki `bgm.wav` (Sakura Pink & Samurai Kumo) dan tersimpan per pengguna.

---

## UPDATE 2 & 3: Mode Grup Bersama, Sinkronisasi & Notifikasi

Fitur mode grup bersama memungkinkan pasangan atau teman kencan menentukan budget date dan mencatat jajan bersama dalam satu sesi realtime, dengan dukungan penuh saat offline tanpa mengubah mode pribadi lokal.

### Layar Mode Grup (Layar 16 – 21 & Pengaturan Grup)
1. **Layar 16: Buat atau Gabung Grup** (`JoinOrCreateGroupScreen`): Form pembuatan grup (1–20 karakter), input 6 kotak kode undangan auto-kapitalisasi, serta deteksi status koneksi ramah pengguna.
2. **Layar 17: Kode Undangan & Kelola Anggota** (`GroupInviteScreen`): Tampilan kode 6 huruf alfabet aman tanpa ambigu (`0, O, 1, I, L`), aksi Salin & Bagikan, daftar anggota realtime dengan role Pemilik Grup, slot putus-putus (*dashed member slot*), ganti kode, keluar/keluarkan anggota.
3. **Layar 18: Roda Bersama** (`GroupWheelView`): Terintegrasi di layar Roda via `ScopeSwitcher` (Pribadi vs Grup), presence `lastSeenAt`, kartu putaran terakhir, progress bar sisa budget grup, dan badge lonceng unread.
4. **Layar 19: Catatan Grup & Status Sinkronisasi** (`GroupNotesView`): Daftar pengeluaran bersama dengan avatar pencatat, `SyncBadge` (*Menunggu* / *Terkirim*), `SyncStrip` debounce 1,5 detik + fade out 300ms, disclaimer offline, serta aksi akhiri sesi (`Selesaikan date`).
5. **Layar 20: Aktivitas Grup & Kamus Sinkronisasi** (`GroupActivityScreen`): Log kronologis dengan filter Semua/Roda/Catatan, pemisahan bagian **BARU** vs **SEBELUMNYA**, auto-update `lastReadAt`, dan `SyncLegend`.
6. **Layar 21: Notifikasi & Pengaturan Grup** (`GroupNotificationScreen`): Simulasi perbandingan HP Pelaku vs Anggota Lain dan 4 sakelar persisten per grup (`SharedPreferences`).
7. **Layar 53 & 54: Pengaturan Budget & Permainan Grup** (`GroupBudgetSettingsScreen`): Mode "Dari Permainan" (termasuk kebijakan `spinPolicy` & editor isi roda grup 2–12 slot) dan Mode "Angka Tetap" (nominal langsung `MULAI DATE`).

### Keputusan Arsitektur, Privasi Data & Model Konsistensi
1. **Pemisahan Tegas Data Pribadi vs Data Grup**:
   - **Data Pribadi**: 100% lokal di SQLite Drift; tidak dikirim ke server cloud mana pun.
   - **Data Grup (Supabase PostgreSQL + Realtime + RLS)**: Skrip DDL tersedia di [`supabase_schema.sql`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/supabase_schema.sql) dan dikonfigurasi di [`supabase_config.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/supabase/supabase_config.dart).
2. **Model Data Append-Only & Idempoten**:
   - Catatan pengeluaran dibuat dengan client-side UUID, dihapus via *tombstone* (`deleted = true`), dan sisa budget dihitung secara deterministik dari total catatan aktif agar sinkronisasi offline antar perangkat tidak saling menimpa.

### Keputusan Biaya & Keterbatasan Notifikasi Background
- **Mode Supabase Realtime Listener (Default, Rp0 Gratis)**: Notifikasi sistem Android dan `InAppBanner` berjalan penuh selama proses aplikasi aktif (*foreground* maupun *background* selama soket OS belum dibekukan).
- **Opsi Cloud Functions + FCM Data-Only**: Tersedia template di direktori [`functions/`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/functions) untuk skenario push *data-only* saat proses aplikasi dimatikan total (*terminated* / *cold state*).
- `NotificationCoordinator` menjaga filter `actorUid == currentUid` (*ownAction*), penyaluran `InAppBanner` saat *resumed* vs notifikasi sistem saat di luar layar, dan kunci deduplikasi deterministik `evt:{gid}:{eventId}`.

---

## UPDATE 4: Sistem 10 Tema, Animasi Pergantian, Musik Latar & Ikon Dinamis

### 1. Registry 10 Tema & Live Switching Tanpa Restart
- **Model Token Tunggal** ([`putar_theme.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/putar_theme.dart)): `PutarTheme` menampung warna, tipografi, radius, border, offset bayangan keras, `PutarIconStyle` (`iconStyle`, `navIconStyle`, `pointerStyle`, `logoStyle`), `PutarMascotKind?`, `PutarCelebrationStyle`, `PutarWheelDecor`, `PutarScreenDecor`, `PutarBackgroundPattern`, `PutarProgressStyle`, `PutarCardDecor`, `PutarSplashStyle`, `soundPackId`, `notificationChannelSuffix`, `motionScale`, `hasBgm`/`bgmAsset`, fungsi `textOn(Color)`, dan peta teks [`PutarCopyKeys`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/putar_theme.dart).
- **Registrasi Dinamis** ([`putar_theme_registry.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/putar_theme_registry.dart)): `PutarThemeRegistry.themes` / `PutarTheme.allThemes` mendaftarkan kesepuluh tema secara terpusat sehingga UI layar bebas dari percabangan `if (theme.id == ...)`.
- **Controller, Overlay & Pre-`runApp` Init** ([`theme_controller.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/theme_controller.dart) & [`main.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/main.dart)):
  - `readInitialThemeFromPrefs()` membaca kunci `kThemePreferenceKey = 'pj_theme_id'` dari `SharedPreferences` **sebelum `runApp`** dan meneruskannya ke `initialThemeProvider` serta `SoundService.instance.prepareSplashJingle(soundPackId: initialTheme.soundPackId)` agar `SplashScreen` langsung memakai tema tersimpan.
  - `ThemeController.setTheme` / `setThemeById` mengganti tema secara **live tanpa restart** (`themeAnimationDuration: const Duration(milliseconds: 580)` dengan `Curves.easeInOutCubic` di `PutarJajanApp`), memancarkan gelombang radial halus berurutan (*sequence-tracked*) pada setiap ketukan via [`ThemeTransitionOverlay`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/theme_transition_overlay.dart), melakukan morphing halus pada [`LogoWidget`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/painters/logo_painter.dart) dan ikon [`BottomNavBar`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/navigation/bottom_nav_bar.dart), serta memicu `applyThemeSideEffects` (paket audio, jadwal ulang notifikasi Android, dan sinkronisasi ikon aplikasi via [`AppIconService`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/app_icon_service.dart)).

### 2. Komponen Kustom Maskot, Dekorasi & Selebrasi
- **`MochiPainter` & `ThemeMascotWidget`** ([`mochi_painter.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/painters/mochi_painter.dart), [`theme_mascot_painter.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/painters/theme_mascot_painter.dart)): CustomPainter untuk Mochi, Bu Mangkok, Kepi, Bintang Laut Senang, Koin Pixel 12×12, Si Kendi, Si Caping, Si Lentera, Hana-chan, dan Si Kabuto dengan kedipan, ketukan interaktif (`SoundService.playMascotTap`), serta mode gerak berkurang (*reduced motion*).
- **`PutarScaffold` & Dekorasi** ([`themed_decorations.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/widgets/themed_decorations.dart)): pola latar (`solid`, `batik`, `beachGradient`, `grid`, kawung, sawah, candi, kelopak Sakura melayang, sumi Samurai), hiasan atas layar (`awning`, `wave`, `arcadeHud`, pita kawung, bukit sawah, stupa & bintang, ranting sakura, awan & matahari Samurai), serta overlay scanline (`PutarScanlineOverlay`), watermark kanji (`PutarWatermarkOverlay`), dan lapisan kilau (`gloss_painter.dart`).
- **`ThemeCelebrationField` & `ConfettiField`** ([`theme_celebration_painter.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/painters/theme_celebration_painter.dart), [`confetti_painter.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/painters/confetti_painter.dart)): merender konfeti Pasar Malam, partikel hati Kucing Manis, serpih cabai Warung Senja, gelembung naik Pantai Santai, konfeti pixel Arcade Retro, berlian emas Batik Sogan, bulir padi Sawah Teduh, kunang-kunang Langit Candi, kelopak Sakura, dan awan Samurai secara deterministik serta statis saat `disableAnimations` aktif.

### 3. Layar Pilih Tema (Layar 22) & Pengaturan (Layar 50–51)
- **[`SettingsScreen`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/screens/settings_screen.dart)** (route `/settings`): Menampilkan **KARTU 1: TEMA** berisi deretan kartu pratinjau horizontal scrollable untuk semua 10 tema (`ketuk = ganti seketika`) serta tautan **"Lihat semua tema"** menuju Layar 22. Pada kartu **Suara dan getar** terdapat sakelar **Musik latar** yang hanya muncul untuk tema ber-`bgm.wav` (Sakura Pink & Samurai Kumo).
- **[`ThemeSelectionScreen`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/screens/theme_selection_screen.dart)** (route `/themes`): Merender grid 2 kolom dinamis berisi kesepuluh tema dari registry (5 baris, tanpa kartu placeholder) dengan pratinjau maskot/roda ([`theme_preview_painters.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/widgets/theme_preview_painters.dart)), daftar **"Yang ikut berubah"**, tombol konfirmasi dinamis (`"Pakai ..."`), dan label TalkBack penuh.

### 4. Audio & Notifikasi 10 Tema (50 Channel Android)
- **Audio**: `kucing_manis` menggunakan `assets/audio/kucing/` (`27` WAV), `sakura_pink` menggunakan `assets/audio/sakura/` (`25` WAV termasuk `furin.wav` & `bgm.wav`), `samurai_kumo` menggunakan `assets/audio/samurai/` (`25` WAV termasuk `gong.wav` & `bgm.wav`), sedangkan enam tema lain memakai `assets/audio/pasar_malam/` (`23` WAV).
- **Musik Latar**: `SoundService` mengelola pemutar BGM terpisah (loop 32 detik, fade 800ms ke 25% volume efek, duck ke 40% selama 1,5 detik saat `win_lolos`/`over_budget`, berhenti saat aplikasi ke latar/ganti tema, memeriksa `AudioManager.isMusicActive` via MethodChannel `com.putarjajan.putar_jajan/audio_manager` di [`MainActivity.kt`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/MainActivity.kt)).
- **Notifikasi Android 8+ (10 Tema × 5 Slot = 50 Channel)**:
  - **Pasar Malam**: ikon `ic_stat_notification`, channel `channel_ongoing`, `channel_warning_v2`, `channel_reminder_v2`, `channel_expense_logged_v2`, `channel_group_activity_v2`.
  - **Kucing Manis**: ikon vektor `ic_stat_notification_kucing`, suffix `kucing_v1`, suara raw `notif_warning_kucing` / `notif_reminder_kucing`.
  - **Warung Senja**: ikon vektor `ic_stat_notification_warung_senja`, suffix `warung_senja_v1`, suara `notif_warning` / `notif_reminder`.
  - **Pantai Santai**: ikon vektor `ic_stat_notification_pantai_santai`, suffix `pantai_santai_v1`, suara `notif_warning` / `notif_reminder`.
  - **Arcade Retro**: ikon vektor `ic_stat_notification_arcade_retro`, suffix `arcade_retro_v1`, suara `notif_warning` / `notif_reminder`.
  - **Batik Sogan**: ikon vektor `ic_stat_notification_batik_sogan`, channel `channel_*_batik_sogan_v1`, suara `notif_warning` / `notif_reminder`.
  - **Sawah Teduh**: ikon vektor `ic_stat_notification_sawah_teduh`, channel `channel_*_sawah_teduh_v1`, suara `notif_warning` / `notif_reminder`.
  - **Langit Candi**: ikon vektor `ic_stat_notification_langit_candi`, channel `channel_*_langit_candi_v1`, suara `notif_warning` / `notif_reminder`.
  - **Sakura Pink**: ikon vektor `ic_stat_notification_sakura_pink`, channel `channel_*_sakura_pink_v1`, suara raw `notif_warning_sakura` / `notif_reminder_sakura`.
  - **Samurai Kumo**: ikon vektor `ic_stat_notification_samurai_kumo`, channel `channel_*_samurai_kumo_v1`, suara raw `notif_warning_samurai` / `notif_reminder_samurai`.
  - Seluruh copy sistem notifikasi (pengingat mingguan, ongoing budget, peringatan 80%, streak) membaca peta `PutarCopyKeys` tema aktif.

### 5. Ikon Launcher Dinamis & Keterbatasan Splash Native Android 12+
Aplikasi menyelaraskan **ikon launcher Android adaptif (API 26+ dan fallback API 24–25) serta ikon & warna `TaskDescription` di Recent Apps** untuk **seluruh 10 tema**:
- **10 Komponen Launcher** ([`AndroidManifest.xml`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/AndroidManifest.xml)):
  - `.MainActivity` (`@mipmap/ic_launcher`, `@style/LaunchTheme` `#FFD23F`)
  - [`KucingLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/KucingLauncherActivity.kt) (`@mipmap/ic_launcher_kucing`, `@style/LaunchThemeKucing` `#FFF0F5`)
  - [`WarungSenjaLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/WarungSenjaLauncherActivity.kt) (`@mipmap/ic_launcher_warung_senja`, `@style/LaunchThemeWarungSenja` `#FFE8CF`)
  - [`PantaiSantaiLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/PantaiSantaiLauncherActivity.kt) (`@mipmap/ic_launcher_pantai_santai`, `@style/LaunchThemePantaiSantai` `#E6F6FB`)
  - [`ArcadeRetroLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/ArcadeRetroLauncherActivity.kt) (`@mipmap/ic_launcher_arcade_retro`, `@style/LaunchThemeArcadeRetro` `#EAF4D3`)
  - [`BatikSoganLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/BatikSoganLauncherActivity.kt) (`@mipmap/ic_launcher_batik_sogan`, `@style/LaunchThemeBatikSogan` `#F3E3C3`)
  - [`SawahTeduhLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/SawahTeduhLauncherActivity.kt) (`@mipmap/ic_launcher_sawah_teduh`, `@style/LaunchThemeSawahTeduh` `#E9F2DC`)
  - [`LangitCandiLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/LangitCandiLauncherActivity.kt) (`@mipmap/ic_launcher_langit_candi`, `@style/LaunchThemeLangitCandi` `#E8E3F3`)
  - [`SakuraPinkLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/SakuraPinkLauncherActivity.kt) (`@mipmap/ic_launcher_sakura_pink`, `@style/LaunchThemeSakuraPink` `#FFE8F1`)
  - [`SamuraiKumoLauncherActivity`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/SamuraiKumoLauncherActivity.kt) (`@mipmap/ic_launcher_samurai_kumo`, `@style/LaunchThemeSamuraiKumo` `#0D0E11`)
- **Perpindahan Aman Tanpa Force-Close** ([`MainActivity.kt`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/MainActivity.kt) & [`AppIconService`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/theme/app_icon_service.dart)): `TaskDescription` diperbarui seketika di latar depan (termasuk konversi drawable-ke-bitmap untuk API 24–27), sementara pengaktifan komponen launcher tujuan & penonaktifan komponen lain (`setComponentEnabledSetting` dengan `DONT_KILL_APP`) dilakukan pada `onStop()`.
- **Keterbatasan Splash Native Android 12+**: Pada Android 12+ (API 31+), splash sistem dikontrol langsung oleh launcher OS dari tema komponen `LAUNCHER` yang sedang aktif sebelum engine Flutter hidup (atau tetap memakai splash default `.MainActivity` bila aplikasi diluncurkan langsung dari IDE / deep-link), dan Android dapat menunda pembaruan cache ikon di home screen beberapa detik setelah `onStop()`. Di dalam frame Flutter pertama, [`SplashScreen`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/splash/splash_screen.dart) membaca `readInitialThemeFromPrefs()` sehingga visual splash, animasi, dan audio langsung selaras dengan tema aktif.

### 6. Audit Cakupan Layar & Status Implementasi (Bagian 9–11 `UPDATE_4_TEMA_KUCING.md`)
Prinsip implementasi menggunakan **satu kode layar untuk seluruh tema** pada `38` berkas fitur di `lib/features/`.

- **Layar Khusus Tema (komponen dekoratif dipilih via token `PutarTheme`)**:
  - Layar `22` Pilih Tema: [`theme_selection_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/screens/theme_selection_screen.dart)
  - Layar `23` Putar Roda: [`wheel_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/wheel_screen.dart) & [`group_wheel_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_wheel_view.dart)
  - Layar `24` Lagi Ngedate: [`active_date_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/date/active_date_screen.dart) & [`group_notes_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_notes_view.dart)
  - Layar `25` Hasil Akhir Solo: [`date_result_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/date/date_result_screen.dart)
  - Layar `26` Maskot, Ikon & Palet: [`brand_system_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/brand_system_screen.dart)
  - Layar `27` Splash: [`splash_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/splash/splash_screen.dart)
  - Layar `50` & `51` Pengaturan: [`settings_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/screens/settings_screen.dart)
  - Layar `68` & `69` Hasil Akhir Grup (Lolos & Lewat): [`group_date_result_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_date_result_screen.dart)

- **Layar Token-Saja (Seluruh Fitur Terpasang di `lib/features/`)**:
  - Solo (`28`–`37`): [`onboarding_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/onboarding/onboarding_screen.dart), [`custom_wheel_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/wheel/custom_wheel_screen.dart), [`history_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/history/history_screen.dart), in-app banner/toast & [`notification_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/notifications/notification_service.dart) + [`notification_debug_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/notifications/screens/notification_debug_screen.dart), [`games_hub_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/games_hub_screen.dart), [`dice_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/dice_screen.dart), [`capsule_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/capsule_screen.dart), [`envelope_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/envelope_screen.dart), [`coin_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/games/coin_screen.dart).
  - Grup (`38`–`67`): [`join_or_create_group_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/join_or_create_group_screen.dart), [`group_invite_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_invite_screen.dart), [`group_wheel_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_wheel_view.dart), [`group_notes_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_notes_view.dart), [`group_activity_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_activity_screen.dart), [`group_notification_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_notification_screen.dart), [`group_budget_settings_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_budget_settings_screen.dart), [`group_games_hub_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_games_hub_view.dart), [`group_dice_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_dice_screen.dart), [`group_capsule_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_capsule_screen.dart), [`group_envelope_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_envelope_screen.dart), [`group_coin_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_coin_screen.dart), [`group_history_view.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_history_view.dart), [`group_date_detail_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/group/screens/group_date_detail_screen.dart).
  - **Catatan Integrasi Layar**: Fitur **Layar 52 (Kelola Grup)** terintegrasi pada aksi `"Kelola"` di `GroupWheelView`, `SettingsScreen`, dan `GroupInviteScreen`; fitur **Layar 67 (Selesaikan Date)** terintegrasi pada alur `"Selesaikan date"` di `GroupNotesView` dan `GroupDateDetailScreen`. Seluruh fitur Solo maupun Grup sudah terpasang di codebase sehingga tidak ada layar bertema yang tertunda menunggu update lain.

---

## UPDATE 5: In-App Updater (Pembaruan APK Langsung dari Aplikasi)

Aplikasi dapat memeriksa, mengunduh, memverifikasi, dan membuka pemasang APK pembaruan **tanpa Play Store**:

- **Konfigurasi** ([`app_update_config.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/updates/app_update_config.dart)): `AppUpdateConfig.manifestUrl` membaca `String.fromEnvironment('UPDATE_MANIFEST_URL')` dengan default `https://raw.githubusercontent.com/ESTAS-crypto/aplikasi-budget/main/update/version.json`. Dapat ditimpa saat build:
  ```bash
  flutter build apk --release --dart-define=UPDATE_MANIFEST_URL=https://domain-anda.example/updates/version.json
  ```
  Jika URL kosong, pemeriksaan otomatis dilewati dan tombol manual menampilkan pesan "Pembaruan belum diatur".
- **Layanan** ([`app_update_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/updates/app_update_service.dart), [`app_update_models.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/updates/app_update_models.dart)): mengambil manifest JSON, membandingkan `versionCode` dengan `buildNumber` aplikasi terpasang (`package_info_plus`), mengunduh APK secara streaming ke `getExternalStorageDirectory()/updates/` (fallback dokumen internal) sambil melaporkan progres byte, menghitung **SHA-256 bertahap** (`crypto`) dan menghapus berkas sementara bila checksum gagal atau dibatalkan.
- **Dialog bertema** ([`app_update_dialog.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/updates/app_update_dialog.dart)): memakai token `PutarTheme` dan ikon `CustomPainter` (tanpa ikon Material/emoji). Alur: `tersedia` → `cek izin` → `izin diperlukan` → `mengunduh (progres %)` → `membuka pemasang` → `siap dipasang` (`Pasang`/`Tutup`), dengan state error + `Coba lagi`. Pembaruan `mandatory: true` menampilkan chip "Wajib dipasang" dan menyembunyikan tombol "Nanti".
- **Integrasi**:
  - `SettingsScreen` tab **Aplikasi**: kartu **"Pembaruan aplikasi"** (di bawah kartu Nama tampilan / teks versi, di luar viewport golden lama) menampilkan versi terpasang dan tombol **"Cek pembaruan"**.
  - [`main.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/main.dart): pengecekan otomatis sekali `6` detik setelah aplikasi dibuka (`AppUpdateConfig.autoCheckDelay`); kegagalan jaringan diabaikan tanpa mengganggu pengguna.
- **Native Android**:
  - [`MainActivity.kt`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/kotlin/com/putarjajan/putar_jajan/MainActivity.kt): MethodChannel `com.putarjajan.putar_jajan/app_updater` menyediakan `canInstallPackages` (Android 8+ `canRequestPackageInstalls`), `openInstallPermissionSettings` (`ACTION_MANAGE_UNKNOWN_APP_SOURCES` untuk paket ini), dan `installApk` (membuka pemasang via `FileProvider` + `ACTION_VIEW` + `FLAG_GRANT_READ_URI_PERMISSION`).
  - [`AndroidManifest.xml`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/AndroidManifest.xml): izin `REQUEST_INSTALL_PACKAGES` dan provider `androidx.core.content.FileProvider` (`authority = ${applicationId}.fileprovider`) dengan [`file_paths.xml`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/android/app/src/main/res/xml/file_paths.xml) yang memetakan `external-files-path`/`files-path` folder `updates/`.

### Format `update/version.json`

Manifest wajib berupa objek JSON dengan `versionCode` bilangan bulat positif, `versionName`, `apkUrl` (http/https), dan `sha256` (64 heksadesimal; awalan `sha256:` diterima). Field lain opsional:

```json
{
  "versionCode": 2,
  "versionName": "1.1.0",
  "apkUrl": "https://github.com/ESTAS-crypto/aplikasi-budget/releases/download/v1.1.0/app-release.apk",
  "sha256": "<64-karakter sha256 berkas APK>",
  "sizeBytes": 104400000,
  "releaseNotes": "Perbaikan bug & peningkatan performa",
  "mandatory": false
}
```

- `versionCode` harus **lebih besar** dari `buildNumber` di `pubspec.yaml` (`version: 1.0.0+1` → versionCode `1`). Naikkan `version: 1.1.0+2` saat merilis pembaruan. Manifest [`update/version.json`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/update/version.json) saat ini berisi APK final `1.0.0+1` (`versionCode: 1`, SHA-256 `DD1AF3D3…6968744D`, `110085932` byte) sehingga build yang sama tidak diminta memasang ulang; setelah APK baru diunggah, naikkan `versionCode` di manifest mengikuti `pubspec.yaml`.
- `releaseNotes` boleh berupa string atau array string (tiap item menjadi baris `- ...`).
- `sizeBytes` opsional; jika diisi dipakai untuk memperkirakan progres sebelum header `Content-Length` diterima.

### Publikasi & Hosting

1. **GitHub Releases (paling mudah)**: unggah `app-release.apk` sebagai aset rilis (mis. tag `v1.1.0`), lalu perbarui `update/version.json` di branch `main` dengan `apkUrl` aset tersebut, `sha256`, dan `sizeBytes` APK final. URL default aplikasi akan mengambil manifest dari `raw.githubusercontent.com/.../main/update/version.json` (gunakan `Cache-Control: no-cache` yang sudah dikirim klien).
2. **Supabase Storage**: unggah APK + `version.json` ke bucket publik (mis. `updates`), lalu pakai URL publik bucket. Contoh `UPDATE_MANIFEST_URL=https://<project-ref>.supabase.co/storage/v1/object/public/updates/version.json`.
3. Server/hosting statis lain juga bisa selama manifest dan APK dapat diakses langsung lewat HTTPS.

### Batasan Penting Android & Keamanan

- **Konfirmasi pengguna wajib**: Android tidak mengizinkan pemasangan APK secara senyap. Pada penggunaan pertama, pengguna diarahkan ke pengaturan **"Izinkan dari sumber ini"** (`Install unknown apps`) untuk aplikasi ini; setelah diizinkan dan kembali ke aplikasi, unduhan dilanjutkan otomatis (observer lifecycle) lalu pemasang Android menampilkan layar konfirmasi **Update/Install**.
- **Signing key harus konsisten**: APK pembaruan **wajib ditandatangani dengan keystore yang sama** dengan APK yang sudah terpasang, jika tidak Android menolak pembaruan (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) dan pengguna harus uninstall (data lokal bisa hilang). Saat ini `android/app/build.gradle.kts` bagian release masih memakai `signingConfigs.getByName("debug")`; ganti ke keystore rilis tetap sebelum mendistribusikan pembaruan produksi.
- **Integritas**: SHA-256 diverifikasi terhadap manifest yang diambil melalui HTTPS untuk mendeteksi unduhan rusak/terpotong; manifest sendiri belum ditandatangani secara kriptografis (perlindungan bergantung pada HTTPS dan keamanan hosting).
- Pemeriksaan otomatis berjalan satu kali setelah startup dan tidak menampilkan error jaringan; pengguna selalu dapat memeriksa manual dari **Pengaturan → Aplikasi → Pembaruan aplikasi**.

---

## UPDATE 6: Resource Pack ala ML (Konten Tanpa Pasang Ulang APK)

Selain pembaruan APK, aplikasi dapat mengunduh **resource pack** (konten/aset) di dalam aplikasi lalu langsung memakainya **tanpa memasang ulang APK dan tanpa izin pemasangan**. Alur ini meniru pembaruan aset game (konten diunduh di latar belakang, kode program tetap di APK):

- **Konfigurasi** ([`resource_pack_config.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/resources/resource_pack_config.dart)): `ResourcePackConfig.manifestUrl` membaca `String.fromEnvironment('RESOURCE_MANIFEST_URL')` dengan default `https://raw.githubusercontent.com/ESTAS-crypto/aplikasi-budget/main/update/resources.json`. Dapat ditimpa saat build:
  ```bash
  flutter build apk --release --dart-define=RESOURCE_MANIFEST_URL=https://domain-anda.example/updates/resources.json
  ```
- **Model & Validasi** ([`resource_pack_models.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/resources/resource_pack_models.dart)): memvalidasi `schemaVersion: 1`, `id` paket `[a-z0-9_-]`, `version` bilangan bulat positif, URL `http/https`, `sha256` 64 heksadesimal (awalan `sha256:` diterima), serta jalur berkas yang aman: wajib `audio/<pack>/<nama>.wav` huruf kecil tanpa `..`/backslash (mencegah path traversal). Jalur aset yang sama tidak boleh dioverride oleh dua paket berbeda.
- **Penyimpanan** ([`resource_pack_store.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/resources/resource_pack_store.dart)): berkas terpasang disimpan di `<dokumen aplikasi>/resource_packs/packs/<packId>/v<versi>/audio/...` dengan indeks `index.json`. Paket baru ditulis ke folder sementara `_staging/`, diverifikasi, lalu dipindahkan secara atomik; folder versi lama paket yang sama dihapus dan peta override (`jalur aset -> berkas lokal`) dibangun ulang.
- **Sinkronisasi** ([`resource_pack_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/resources/resource_pack_service.dart)): mengambil katalog JSON, membandingkan `version` paket dengan versi terpasang, hanya mengunduh paket yang lebih baru, melaporkan progres byte per berkas, memverifikasi **SHA-256** tiap berkas (dan `sizeBytes` bila dicantumkan), serta mendukung pembatalan (`ResourcePackCancelToken`). Batas keamanan: katalog `<= 512 KB`, satu berkas `<= 8 MB`, satu paket `<= 40 MB`, total unduhan per sinkronisasi `<= 80 MB`, maksimal `50` paket & `200` berkas per paket. Kegagalan di tengah unduhan tidak mengubah paket lama yang sudah aktif.
- **Integrasi Audio** ([`sound_service.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/utils/sound_service.dart)): `audioSourceForAsset(path)` memilih `DeviceFileSource` (berkas hasil resource pack) bila ada override, atau `AssetSource` bawaan APK. Semua jalur audio in-app ikut memakai resolver ini: 23 SFX, suara maskot ekstra (`meow_*`, `purr`, `furin`, `gong`), jingle splash, dan BGM loop. Setelah paket baru diterapkan, `SoundService.refreshFromResourcePacks()` memuat ulang paket suara aktif (BGM dihentikan lalu diputar lagi bila sakelarnya aktif).
- **Integrasi UI & Startup**:
  - [`main.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/main.dart): indeks resource pack dimuat sebelum `runApp` (agar jingle splash langsung memakai override terbaru), lalu sinkronisasi otomatis berjalan senyap `10` detik setelah aplikasi dibuka (`ResourcePackConfig.autoSyncDelay`); kegagalan jaringan diabaikan. Jika ada paket baru, audio langsung dimuat ulang.
  - [`settings_screen.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/features/settings/screens/settings_screen.dart): kartu **"Konten tambahan"** di tab **Aplikasi** (di bawah kartu Pembaruan aplikasi, di luar viewport golden lama) menampilkan status berkas aktif dan tombol **"Cek konten"**.
  - [`resource_pack_dialog.dart`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/lib/core/resources/resource_pack_dialog.dart): dialog bertema (`PutarTheme`, ikon `CustomPainter`) dengan state `Memeriksa katalog konten` -> `Mengunduh <paket> (x/y) n%` + progress bar -> `Selesai`/`Dibatalkan`/`Gagal` + `Coba lagi`.

### Format `update/resources.json`

```json
{
  "schemaVersion": 1,
  "packs": [
    {
      "id": "kucing_plus",
      "version": 1,
      "title": "Kucing Manis Plus",
      "description": "Suara kucing lebih gemas",
      "files": [
        {
          "path": "audio/kucing/ui_tap.wav",
          "url": "https://<project>.supabase.co/storage/v1/object/public/updates/packs/kucing_plus/ui_tap.wav",
          "sha256": "<64-karakter sha256 berkas>",
          "sizeBytes": 18432
        },
        {
          "path": "audio/kucing/meow_1.wav",
          "url": "https://<project>.supabase.co/storage/v1/object/public/updates/packs/kucing_plus/meow_1.wav",
          "sha256": "<64-karakter sha256 berkas>",
          "sizeBytes": 24576
        }
      ]
    }
  ]
}
```

- **Menaikkan versi paket**: naikkan `version` paket (mis. `1` -> `2`) dan cantumkan **seluruh berkas** yang ingin dipakai versi baru (folder versi lama dihapus, jadi daftar berkas adalah pengganti utuh untuk paket tersebut). Untuk mengganti sebagian saja, cukup daftar berkas yang dioverride; aset lain tetap memakai bawaan APK.
- **Mengganti BGM**: override `audio/sakura/bgm.wav` atau `audio/samurai/bgm.wav` (tema yang memiliki BGM). Menambah BGM untuk tema tanpa `hasBgm` tetap butuh perubahan APK.
- **Yang bisa diupdate tanpa APK**: seluruh berkas `audio/*.wav` yang sudah dipakai aplikasi (5 paket suara: `pasar_malam`, `kucing`, `sakura`, `samurai` + jingle splash & BGM loop).
- **Yang tetap butuh APK baru**: kode fitur/Dart, token warna/painter/maskot tema, ikon launcher, izin/plugin native, serta suara notifikasi Android `res/raw` (notifikasi sistem memakai resource native).
- **Publikasi**: unggah berkas WAV ke hosting publik (Supabase Storage bucket publik / GitHub Releases / hosting statis) dan arahkan `url` absolut berekstensi HTTPS. Katalog default di repo ada di [`update/resources.json`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/update/resources.json) (saat ini `packs: []` sehingga aplikasi melaporkan konten sudah terbaru). Pengguna juga dapat memeriksa manual lewat **Pengaturan → Aplikasi → Konten tambahan → Cek konten**.

---

## Pengujian Otomatis & Analisis Statis

Jalankan analisis statis dan seluruh suite pengujian (`test/`) menggunakan perintah:
```bash
flutter analyze --no-pub
flutter test --no-pub
```

Cakupan suite pengujian pada direktori `test/`:
- **Tema & Golden (`test/theme/`)**:
  - `pasar_malam_golden_test.dart` (baseline visual Pasar Malam; golden lama tidak ditimpa)
  - `theme_controller_test.dart` (persistensi `pj_theme_id`, `readInitialThemeFromPrefs`, switch live 10 tema, `AppIconService`, & `ThemeTransitionOverlay`)
  - `kucing_t2_test.dart` (palet, tipografi, radius, bayangan, ikon & painter 10 tema)
  - `kucing_t3_test.dart` (maskot `Mochi`, `BuMangkok`, `Kepi`, `Koin Pixel`, selebrasi, `SplashScreen` & `GroupDateResultScreen`)
  - `kucing_t4_test.dart` (paket audio `pasar_malam`/`kucing`/`sakura`/`samurai` — 23 SFX + ekstra + `bgm.wav` 32 detik, 50 channel & ikon notifikasi 10 tema, ketuk maskot `furin`/`gong` throttle 600ms, platform channel `AudioManager.isMusicActive`, BGM 25% fade 800ms + duck 40% 1,5 detik + stop lifecycle/ganti tema + simulasi 30 menit tanpa bocor + persistensi `pj_bgm_enabled`, launcher/manifest/style/raw 10 tema, serta `InAppBanner`)
  - `kucing_t5_test.dart` (kelengkapan `PutarCopyKeys` 10 tema, rasio kontras WCAG AA `>= 4.5:1` di kesepuluh tema, audit 100% zero Material `Icons.*` di `lib/`, `ThemeSelectionScreen` grid 2 kolom 10 tema tanpa placeholder + switch live seluruh tema, TalkBack `Semantics` & reduced motion, serta 90 golden `t5_matrix/` — 20 golden `theme_selection` untuk 10 tema × 2 lebar dan 70 golden 7 layar utama untuk 5 tema awal — plus anti-overflow seluruh 10 tema (layar utama + layar tambahan) pada `320dp` & `390dp` dengan `textScale: 1.3`)
- **Pengaturan (`test/settings_screen_test.dart`)**: `BookmarkTabBar`, gulir horizontal `KARTU 1: TEMA` untuk kesepuluh tema, preferensi audio & getar, sakelar **Musik latar** yang hanya tampil pada tema ber-`bgm.wav` dan tersimpan per pengguna, navigasi ke `/themes`, serta kartu **Pembaruan aplikasi** (versi terpasang, pesan server belum diatur, dan pembukaan dialog saat pembaruan tersedia).
- **In-App Updater (`test/updates/app_update_test.dart`)**: parsing & validasi manifest `version.json`, perbandingan `versionCode`, error HTTP/timeout/manifest rusak, unduhan streaming + progres byte + verifikasi SHA-256 + pembersihan part file, pembatalan unduhan, MethodChannel native `app_updater`, alur dialog bertema (izin → lifecycle resume → unduh → verifikasi → pasang → tutup, batal, error + coba lagi, mode wajib, anti-overflow 320dp), serta audit sumber `AndroidManifest.xml`, `FileProvider`, `MainActivity.kt`, dan `UPDATE_MANIFEST_URL`.
- **Resource Pack (`test/resources/resource_pack_test.dart`)**: validasi katalog & path aset WAV, indeks/override/commit atomik `ResourcePackStore`, sinkronisasi `ResourcePackSyncService` (unduh paket baru + progres + SHA-256 + ukuran, lewati paket yang sama, update versi tanpa unduh ulang paket lain, error 404/500/timeout/checksum/HTTP/size, pembatalan, sinkronisasi bersamaan), resolver `audioSourceForAsset` (`DeviceFileSource` vs `AssetSource`) + `SoundService.refreshFromResourcePacks`, serta widget `ResourcePackSyncDialog` (progres → selesai, terbaru, batal, error + coba lagi, anti-overflow 320dp). Kartu **Konten tambahan** di `SettingsScreen` juga diuji pada `test/settings_screen_test.dart`.
- **Inti Solo & Notifikasi (`test/`)**: `unit_tests.dart`, `widget_test.dart`, `notification_coordinator_test.dart`, `notification_aggregation_watermark_test.dart`, `notification_call_guard_test.dart`, `notification_settings_observability_test.dart`, `scheduled_reminder_idempotent_test.dart`, `member_kick_leave_eviction_test.dart`.
- **Mode Grup (`test/` & `test/group/`)**: `group_stage_g1_test.dart`–`group_stage_g5_test.dart`, `group_stage_g7_test.dart`, `group_activity_notification_test.dart`, `group_d3_test.dart`–`group_d5_test.dart`, `group_end_session_test.dart`, `group_f1_owner_unlocked_test.dart`–`group_f3_notification_test.dart`, `group_fixes_test.dart`, `group_game_service_test.dart`, `group_games_hub_test.dart`, serta `group_h1_history_calc_test.dart`–`group_h6_end_result_and_sync_test.dart`.

---

## Panduan Build Rilis Android

### 1. Prasyarat Keystore & Signing
Pastikan konfigurasi signing di `android/app/build.gradle.kts` menggunakan keystore rilis produksi Anda.

### 2. Konfigurasi R8 & ProGuard
Aturan ProGuard telah dikonfigurasi di `android/app/proguard-rules.pro` untuk menjaga kelas krusial (Flutter engine, Drift/SQLite native libraries, Flutter Local Notifications, dan Java 8+ core library desugaring).

### 3. Build APK Rilis
```bash
flutter build apk --release
```
Berkas keluaran: `build/app/outputs/flutter-apk/app-release.apk`.

Untuk mengarahkan in-app updater ke server manifest lain, tambahkan `--dart-define=UPDATE_MANIFEST_URL=https://...` pada perintah build. Naikkan `version: x.y.z+n` di `pubspec.yaml` (nilai `n` adalah `versionCode` Android) setiap merilis pembaruan, lalu perbarui `update/version.json` dengan `sha256` & `sizeBytes` APK baru.

Untuk mengarahkan resource pack ke katalog konten lain, tambahkan `--dart-define=RESOURCE_MANIFEST_URL=https://...`; perbarui `update/resources.json` setiap merilis paket konten/audio baru (tidak perlu menaikkan versi APK).

### 4. Build Android App Bundle (AAB)
```bash
.\android\gradlew.bat -p android bundleRelease
```
Berkas keluaran: `build/app/outputs/bundle/release/app-release.aab`.

---

## Penjelasan Teknis Notifikasi Luar Aplikasi (Background Push)

### 1. Fakta Teknis
Listener database realtime hanya aktif selama proses aplikasi berjalan di memori. Ketika aplikasi berada di latar belakang dalam waktu lama atau dimatikan oleh pengguna (*terminated* / *killed*), sistem operasi Android membekukan koneksi soket sehingga notifikasi aktivitas anggota lain membutuhkan pemicu push dari sisi server.

### 2. Opsi Server Push: Cloud Functions + FCM Data-Only
Template Cloud Function pemicu tersedia di [`functions/index.js`](file:///c:/Users/MyBook%20Hype%20AMD/OneDrive/Documents/coding/aplikasi%20budget/functions/index.js):
- **Pemicu Otomatis**: Fungsi `onGroupEventCreated` aktif pada event baru di grup.
- **Pesan Data-Only**: Dikirim tanpa blok `notification` standar agar payload diproses oleh `NotificationCoordinator` di perangkat penerima.
- **Filter & Deduplikasi Satu Pintu**:
  - Jika `actorUid == currentUid` (aksi sendiri), event diabaikan (`ownAction`).
  - Jika aplikasi berada di latar depan (*resumed*), menampilkan `InAppBanner`.
  - Jika aplikasi di latar belakang atau tertutup, menampilkan notifikasi sistem Android sesuai channel tema aktif.
  - Kunci deduplikasi deterministik `evt:{gid}:{eventId}` mencegah duplikasi notifikasi susulan saat aplikasi dibuka kembali.

