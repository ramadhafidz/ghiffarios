## Context

GhiffariOS memakai Plasma 6 dan menjalankan Quickshell dari `home/ghiffari/modules/desktop/quickshell.nix`; modul tersebut sudah mendefinisikan top bar glass dengan pill jam di tengah dan dock terpisah. Tambahkan dynamic island sebagai pill tengah top bar yang selaras dengan gaya itu, ringan saat idle, dan melebar hanya untuk interaksi atau event aktif. Pilihan yang diminta: fitur seimbang (MPRIS, preview notifikasi bila tidak mengambil alih DBus, indikator volume/mikrofon), expand saat diklik, lalu kembali ringkas otomatis.

## Approach

1. Tambahkan komponen QML `DynamicIsland.qml` melalui `home.file` di `home/ghiffari/modules/desktop/quickshell.nix`, dan masukkan instance-nya ke `shell.qml`. Ganti pill jam tengah yang sekarang tertanam di `TopBar.qml` dengan komponen ini agar island memakai slot yang sama dan tidak menumpuk atau menutupi jam/panel lain. Pertahankan top bar kiri/kanan, menu, dock, autostart, dan gaya glass yang ada.
2. Implementasikan dua keadaan visual pada komponen: ringkas saat idle dan lebar saat expand atau event aktif. Gunakan `Behavior`/`NumberAnimation` pada lebar, opacity, dan elemen masuk/keluar dengan easing halus; animasi hanya berjalan pada transisi, bukan frame loop. Klik kapsul mengunci/membuka expanded state; setelah interaksi/event berhenti, timer satu-shot mengembalikan kapsul ke keadaan ringkas. Saat idle tampilkan tanggal/jam agar fungsi pill tengah lama tetap ada. Batasi teks panjang dengan elide dan jangan membuat item meluber di lebar layar laptop.
3. Gunakan `Quickshell.Services.Mpris` singleton `Mpris.players` untuk memilih player yang sedang memutar; jika tidak ada yang bermain, tampilkan player yang tersedia, dan jika daftar kosong sembunyikan kontrol media. Dalam tampilan expanded, tampilkan judul dan artis dengan fallback teks kosong/Unknown, serta tombol previous/play-pause/next yang hanya memanggil aksi jika `canGoPrevious`, `canTogglePlaying`, atau `canGoNext` mengizinkan. Tampilkan progress seek hanya jika player melaporkan panjang dan kemampuan seek; refresh posisi paling banyak sekali per detik hanya ketika playback aktif dan detail media sedang terlihat, sesuai dokumentasi MPRIS Quickshell. Tanpa player, tidak ada error atau placeholder palsu.
4. Gunakan `Quickshell.Services.Pipewire.Pipewire` dan `PwObjectTracker` untuk mengamati default sink dan source yang tersedia. Ketika volume/mute sink atau source berubah, tampilkan indikator ikon + level/mute selama beberapa detik lalu kembali ringkas; jangan polling. Jika perangkat default null/belum ready, hilangkan indikator yang terkait. Klik indikator membuka `pavucontrol` yang memang sudah dipanggil top bar saat ini; jangan ubah layanan audio atau mengubah level sebagai efek samping.
5. Untuk preview notifikasi, jangan membuat `NotificationServer` Quickshell sebagai pemilik `org.freedesktop.Notifications`: pada sesi yang diperiksa, Plasma (`plasmashell`) sudah memiliki nama bus tersebut, dan mengambilnya berisiko menghentikan notifikasi Plasma. Hanya implementasikan preview jika versi Quickshell yang dipakai menyediakan cara pasif/didukung untuk menerima notifikasi tanpa mengklaim nama bus dan tanpa service tambahan; jika tidak ada API seperti itu, biarkan notifikasi hanya ditangani Plasma dan lanjutkan komponen tanpa preview. Jangan memakai polling atau meluncurkan monitor subprocess persisten.
6. Pertahankan instalasi `pkgs.quickshell` dan autostart yang sudah ada; tidak menambah dependency. Impor API hanya pada komponen island. Beri kontrol interaktif `MouseArea`/button accessible secara visual dan cursor pointer, serta pastikan event klik child tidak memicu toggle kapsul tak sengaja.

## Critical files & anchors

- `home/ghiffari/modules/desktop/quickshell.nix` — `home.file` untuk `shell.qml`, `TopBar.qml`, dan `Dock.qml`; sumber deklaratif semua file QML QuickShell.
- `home/ghiffari/modules/desktop/hyprland.nix` — autostart QuickShell sudah aktif di Hyprland; tidak perlu mengubahnya.
- `modules/nixos/desktop/default.nix` — Plasma 6 aktif; tidak perlu perubahan sistem.

## Verification

- Jalankan validasi repository yang diwajibkan: `nix flake check --no-build` dari root repo.
- Evaluasi konfigurasi Home Manager/host tanpa aktivasi menggunakan output flake yang ada (`nix eval .#nixosConfigurations.ghiffari-workstation.config.home-manager.users.ghiffari.home.file --json`); pastikan file QML baru dan isi deklarasinya termasuk dalam output.
- Jalankan QuickShell pada konfigurasi yang dirender secara terisolasi bila runtime tersedia; periksa log QML untuk import/property errors. Jangan menjalankan switch atau mengubah sesi live sebagai bagian dari validasi.
- Bukti perilaku end-to-end yang perlu diperiksa saat aplikasi tersedia: idle menampilkan tanggal/jam tanpa animasi berulang; klik mengubah capsule ke expanded dan timer mengembalikannya; saat track MPRIS diputar, judul/artis dan kontrol yang didukung muncul, playback progress tidak diperbarui lebih cepat dari 1 Hz; perubahan volume/mute sink/source memunculkan indikator sementara; tanpa player/perangkat event, island tetap berfungsi dan tidak error. Kirim notifikasi uji hanya jika preview pasif berhasil dibuktikan tanpa merebut `org.freedesktop.Notifications`; jika tidak, verifikasi Plasma tetap menjadi pemilik dan menampilkan notifikasi seperti semula.

## Assumptions & contingencies

- "Ringkas/tertutup saat idle" berarti capsule tetap ada di tengah top bar dalam mode compact (menampilkan tanggal/jam); tidak menghilang seluruhnya. Saat expand atau event, ukurannya melebar dengan animasi lalu kembali compact otomatis.
- User memilih notifikasi dipratinjau bersama Plasma hanya jika dapat dilakukan pasif. Karena sesi sekarang menunjukkan pemilik bus adalah Plasma, implementasi yang aman tidak mengambil alih bus; jika tidak ada API passive yang didukung di versi terpasang, notifikasi preview tidak ditambahkan dan semua notifikasi tetap di Plasma.
- User meminta sistem ringan: tidak ada frame animation/fast polling saat idle, timer posisi media hanya saat dibutuhkan, dan tidak ada service/dependency baru.
