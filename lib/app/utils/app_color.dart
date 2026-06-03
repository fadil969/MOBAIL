import 'package:flutter/material.dart';
abstract class AppColors {

  ///  background SplashScreen
  static const Color splashBackground = Color(0xFF2B5A98);

  /// tombol Masuk di halaman login
  static const Color primary = Color(0xFF205295);

  /// Tombol & teks aktif di halaman kuis ,
  /// progress bar kuis, teks pilihan jawaban
  static const Color primaryDark = Color(0xFF2B5BA6);
  /// Biru primer — digunakan di gradient header
  static const Color primaryGradientStart = Color(0xFF2B5FA6);

  /// ujung gradient header halaman pengaturan & riwayat materi
  static const Color primaryGradientEnd = Color(0xFF3D7AC7);

  /// warna teks "Lupa Kata Sandi?" & link di login
  static const Color primaryDeep = Color(0xFF1E4A8B);

  /// warna chip/filter terpilih di halaman Materi,
  /// teks nama bahasa di card materi, icon ExpansionTile isiMateriJawa
  static const Color primaryBold = Color(0xFF1565C0);

  /// Biru terang — tombol "Mulai Kuis" pada card pulau di Beranda
  static const Color accentBlue = Color(0xFF00A8E8);

  /// Biru teal — background card "Mari mulai berpetualang!" di Beranda,
  /// juga warna foreground tombol di dalamnya
  static const Color tealCard = Color(0xFF5BA4B8);

  /// Biru teal foreground — warna teks tombol di dalam card teal Beranda
  static const Color tealForeground = Color(0xFF4A90A4);

  /// Biru muda — background pilihan bahasa di IslandDetail,
  /// border chip tidak aktif di filter Materi
  static const Color lightBlueChip = Color(0xFFB8D4F1);

  /// Biru muda — background avatar profil
  static const Color avatarBackground = Color(0xFFB8D4E8);

  /// Biru slate — border avatar & icon profil, border card riwayat
  static const Color profileBorder = Color(0xFF2C5F7F);

  // ─────────────────────────────────────────────
  //  WARNA NETRAL
  // ─────────────────────────────────────────────

  /// Putih murni — background mayoritas halaman & teks di atas tombol berwarna
  static const Color white = Colors.white;

  /// Hitam — teks judul utama
  static const Color black = Colors.black;

  /// Hitam 87% opacity — teks body umum, label bottom nav
  static const Color textPrimary = Colors.black87;

  /// Hitam 54% opacity — teks deskripsi di SetelahLogin
  static const Color textSecondary = Colors.black54;

  /// Abu-abu — teks subtitle, hint, label tidak aktif
  static const Color grey = Colors.grey;

  /// Abu-abu shade 100 — fill TextField input
  static const Color inputFill = Color(0xFFF5F5F5); // setara grey.shade100

  /// Abu-abu shade 200 — background gambar placeholder, ikon sosial login,
  /// border tipis card riwayat
  static const Color greyLight = Color(0xFFEEEEEE); // setara grey.shade200

  /// Abu-abu shade 300 — border card, divider, garis bawah bottomNav
  static const Color greyBorder = Color(0xFFE0E0E0); // setara grey.shade300
  /// hint icon search, teks hint TextField
  static const Color greyHint = Color(0xFFBDBDBD); 
  /// teks subtitle card & statistik profil
  static const Color greySubtitle = Color(0xFF757575); 
  /// background container statistik profil
  static const Color statsBackground = Color(0xFFF5F5F5);
  /// Transparan — digunakan untuk container logo & divider
  static const Color transparent = Colors.transparent;
  /// jawaban benar di kuis 
  static const Color correctAnswer = Color(0xFF81C784);
  /// jawaban salah di kuis 
  static const Color wrongAnswer = Color(0xFFE57373);
  /// Background overlay gradient bawah pada gambar card pulau di Beranda
  static const Color imageOverlay = Colors.black;
  /// Warna leaderboard avatar background 
  static const Color leaderboardAvatarBg = Color(0xFFBBDEFB);
  /// Warna leaderboard avatar icon 
  static const Color leaderboardAvatarIcon = Color(0xFF1976D2);
}