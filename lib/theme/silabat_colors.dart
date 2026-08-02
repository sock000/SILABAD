import 'package:flutter/material.dart';

class SilabatColors {
  // WARNA UTAMA (abu premium)
  // WARNA UTAMA (biru muda)
  static const Color primary = Colors.lightBlueAccent; // biru muda (utama)

  // variasi opacity dari primary (HARUS final, bukan const)
  static final Color primaryO10 = primary.withOpacity(0.10);
  static final Color primaryO20 = primary.withOpacity(0.20);
  static final Color primaryO50 = primary.withOpacity(0.50);
  static final Color primaryO80 = primary.withOpacity(0.80);
  static final Color primaryO95 = primary.withOpacity(0.95);

  // PAGE & CARD
  static const Color pageBg = Color(0xFFF7F8FA);
  static const Color cardBg = Colors.white;

  // BORDER card → pakai primary tapi lebih lembut
  static final Color cardBorder = primary.withOpacity(0.35);

  // TEXT
  // Gunakan teks gelap agar kontras dengan latar biru muda
  static const Color textPrimary = Colors.lightBlue;
  static const Color textSecondary = Colors.black;

  // ICON
  static const Color iconPrimary = Colors.lightBlue;
  static final Color iconSecondary = Colors.black;

  // AVATAR BG
  static const Color avatarBg = Color(0xFFE1F5FE);
}
