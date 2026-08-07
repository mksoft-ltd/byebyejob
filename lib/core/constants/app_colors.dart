import 'package:flutter/material.dart';

/// The app's palette. Mirrored in `store_assets/BRAND.md`, which carries the
/// measured contrast table and the reasoning; change one and change the other.
///
/// Every token below that is ever painted as **text or as an icon** clears
/// 4.5:1 against each surface it actually sits on — white, the `background`
/// grey, the filled-field grey, and its own 10% tint, which is the darkest
/// backdrop the status colours get used against. Six of them did not before
/// 2026-08-06; see the note on the status block.
class AppColors {
  AppColors._();

  // Primary palette - trust, professionalism
  static const Color primary = Color(0xFF1E3A5F);
  static const Color primaryLight = Color(0xFF4A6B8A);
  static const Color primaryDark = Color(0xFF0D2137);

  // Accent - calm, supportive
  //
  // [accent] measures 4.32:1 on white and 3.81:1 on the filled-field grey, so
  // it is a colour for **icons, borders, chips and figures set large** (the
  // 3:1 floor for non-text), not for small body text. Where an accent-coloured
  // word is set under 18px, use [accentDark] — 6.61:1 on white — instead.
  static const Color accent = Color(0xFF00897B);
  static const Color accentLight = Color(0xFF4DB6AC);
  static const Color accentDark = Color(0xFF00695C);

  // Background
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF1F5);

  // Status colors
  //
  // These are drawn as the icon and the text *on top of* their own 10% tint
  // (see `InfoCard`), which is the binding surface. At their previous pastel
  // values that combination measured 1.9:1 (warning), 2.2:1 (info), 2.8:1
  // (success) and 3.0:1 (error) against white — every one of them below the
  // 4.5:1 floor, and the worst of them below even the 3:1 non-text floor. They
  // are now the same hues taken down to the Material 800 register, which
  // clears 4.5:1 on white, on `background`, on `surfaceVariant` and on their
  // own tint. The 10% and 30% tints derived from them in `InfoCard` are
  // unchanged in construction and simply come out a shade deeper.
  static const Color success = Color(0xFF2E7031);
  static const Color warning = Color(0xFF9E5E00);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Text colors
  //
  // [textTertiary] is never a fill, only ever a foreground, and it was
  // #999999 — 2.85:1 on white. It carries the bottom navigation's unselected
  // labels, every field hint, and the source/disclaimer lines under the
  // results, so it failed on text the app most needs someone under stress to
  // be able to read.
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF6D6D6D);
  static const Color textOnPrimary = Colors.white;

  // Comparison colors (for offer comparison)
  //
  // Same correction as the status block, and it matters more here: these are
  // the colours on the "your offer versus the statutory minimum" deltas, which
  // is the one screen where a colour carries the answer. Colour is never the
  // only signal there — each row also states the direction in words.
  static const Color positive = Color(0xFF2E7031);
  static const Color negative = Color(0xFFC62828);
  static const Color neutral = Color(0xFF6D6D6D);

  // Red flag severity
  //
  // Backgrounds only — text on them is [textPrimary], which clears 4.5:1 on
  // all three. Deliberately left pale: they tint a card behind a written
  // severity label, and the label is what carries the meaning.
  static const Color severityLow = Color(0xFFFFF8E1);
  static const Color severityMedium = Color(0xFFFFE0B2);
  static const Color severityHigh = Color(0xFFFFCDD2);
}
