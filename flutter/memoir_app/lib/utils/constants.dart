import 'package:flutter/material.dart';

class AppConstants {
  static const String apiBaseUrl = 'https://memoir-api-yewy.onrender.com/api';
  static const String appName = 'Memoir';
  static const String appTagline = 'Your memories, safe forever';
}

class AppColors {
  // Primary — deep saffron / kumkum
  static const Color primary      = Color(0xFFD4621A);
  static const Color primaryLight = Color(0xFFFFF0E0); // sandalwood cream
  static const Color primaryDark  = Color(0xFFB04E10);

  // Section accents — Indian dye palette
  static const Color memoryAccent  = Color(0xFFE8844A); // marigold
  static const Color memoryBg      = Color(0xFFFFF5E6);
  static const Color financeAccent = Color(0xFF2E7D6B); // mehendi green
  static const Color financeBg     = Color(0xFFE8F5F0);
  static const Color chittiAccent  = Color(0xFFC0851A); // turmeric gold
  static const Color chittiBg      = Color(0xFFFFF8E1);
  static const Color healthAccent  = Color(0xFF7B5EA7); // turmeric violet
  static const Color healthBg      = Color(0xFFF0E8F5);
  static const Color vaultAccent   = Color(0xFF1A6B9C); // peacock blue
  static const Color vaultBg       = Color(0xFFE8ECF5);
  static const Color timelineAccent = Color(0xFFD46A6A);
  static const Color timelineBg     = Color(0xFFFFF0F0);

  // Neutrals — warm parchment feel
  static const Color background    = Color(0xFFFDF6EE);
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color textPrimary   = Color(0xFF2C1A0E);
  static const Color textSecondary = Color(0xFF7A6355);
  static const Color divider       = Color(0xFFEDE0D4);

  // Semantic
  static const Color success = Color(0xFF2E7D6B);
  static const Color error   = Color(0xFFB00020);
  static const Color warning = Color(0xFFE65100);
}

class MoodEmojis {
  static const Map<String, String> emojis = {
    'Happy': '😊',
    'Sad': '😢',
    'Excited': '🤩',
    'Peaceful': '😌',
    'Grateful': '🙏',
    'Nostalgic': '🥹',
  };

  static String getEmoji(String mood) => emojis[mood] ?? '😊';
}
