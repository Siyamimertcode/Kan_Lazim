import 'package:flutter/material.dart';

/// Uygulama renk paleti - Kan bağışı temalı kırmızı tonları
class AppColors {
  AppColors._();

  // Ana Renkler
  static const Color primaryRed = Color(0xFFB71C1C);
  static const Color primaryRedLight = Color(0xFFE53935);
  static const Color primaryRedDark = Color(0xFF7F0000);

  // Sekonder Renkler
  static const Color secondaryRed = Color(0xFFD32F2F);
  static const Color accentRed = Color(0xFFFF5252);
  static const Color softRed = Color(0xFFFFCDD2);
  static const Color paleRed = Color(0xFFFFEBEE);

  // Nötr Renkler
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFFAFAFA);
  static const Color background = Color(0xFFF5F5F5);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color darkGrey = Color(0xFF616161);
  static const Color charcoal = Color(0xFF424242);
  static const Color black = Color(0xFF212121);

  // Durum Renkleri
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryRedLight, primaryRed, primaryRedDark],
  );

  static const LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [paleRed, white],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [white, paleRed],
  );

  // Kan Grubu Renkleri
  static Color getBloodTypeColor(String bloodType) {
    switch (bloodType) {
      case 'A+':
      case 'A-':
        return const Color(0xFFE53935);
      case 'B+':
      case 'B-':
        return const Color(0xFFD32F2F);
      case 'AB+':
      case 'AB-':
        return const Color(0xFFC62828);
      case '0+':
      case '0-':
        return const Color(0xFFB71C1C);
      default:
        return primaryRed;
    }
  }
}
