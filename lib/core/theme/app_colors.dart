import 'package:material_ui/material_ui.dart';

class ThemePreset {
  final String id;
  final String name;
  final Color primary;
  final Color dark;
  final Color soft;

  const ThemePreset({
    required this.id,
    required this.name,
    required this.primary,
    required this.dark,
    required this.soft,
  });
}

class AppColors {
  AppColors._();

  // Base light surfaces
  static const Color bgLight = Color(0xFFF7F9FC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color subtleLight = Color(0xFFF1F5F9);
  static const Color inputLight = Color(0xFFF8FAFC);
  static const Color outlineLight = Color(0xFFE2E8F0);
  static const Color canvasBg = Color(0xFFE2E6EC);

  // Base dark surfaces (matching Mobile & Desktop Mode Gelap)
  static const Color bgDark = Color(0xFF0B1120);
  static const Color cardDark = Color(0xFF131E32);
  static const Color inputDark = Color(0xFF0F172A);
  static const Color outlineDark = Color(0xFF1E293B);

  // Typography
  static const Color navy = Color(0xFF132238);
  static const Color muted = Color(0xFF64748B);
  static const Color mutedLight = Color(0xFF94A3B8);
  static const Color textDark = Color(0xFFF8FAFC);

  // Brand & Accents (Primary defaults to Cobalt Blue #2563EB)
  static const Color cobalt = Color(0xFF2563EB);
  static const Color cobaltLight = Color(0xFF3B82F6);
  static const Color cobaltSoft = Color(0xFFEFF6FF);
  static const Color cobaltBorder = Color(0xFFBFDBFE);
  static const Color brandGreen = Color(0xFF05A66B);

  // Semantic colors
  static const Color green = Color(0xFF16A34A);
  static const Color greenDark = Color(0xFF15803D);
  static const Color greenBg = Color(0xFFF0FDF4);
  static const Color greenSoft = Color(0xFFDCFCE7);
  static const Color greenBorder = Color(0xFFBBF7D0);

  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDark = Color(0xFFB45309);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  static const Color red = Color(0xFFDC2626);
  static const Color redSoft = Color(0xFFFEE2E2);
  static const Color redBorder = Color(0xFFFECACA);

  static const List<ThemePreset> presets = [
    ThemePreset(
      id: 'cobalt',
      name: 'Biru Kobalt',
      primary: Color(0xFF2563EB),
      dark: Color(0xFF132238),
      soft: Color(0xFFEFF6FF),
    ),
    ThemePreset(
      id: 'emerald',
      name: 'Hijau WarungKU',
      primary: Color(0xFF05A66B),
      dark: Color(0xFF0F2F21),
      soft: Color(0xFFECFDF5),
    ),
    ThemePreset(
      id: 'terracotta',
      name: 'Terracotta',
      primary: Color(0xFFC2410C),
      dark: Color(0xFF431407),
      soft: Color(0xFFFFF7ED),
    ),
    ThemePreset(
      id: 'indigo',
      name: 'Ungu Elegan',
      primary: Color(0xFF7C3AED),
      dark: Color(0xFF2E1065),
      soft: Color(0xFFF5F3FF),
    ),
    ThemePreset(
      id: 'teal',
      name: 'Teal Segar',
      primary: Color(0xFF0D9488),
      dark: Color(0xFF134E4A),
      soft: Color(0xFFF0FDFA),
    ),
    ThemePreset(
      id: 'slate',
      name: 'Slate Minimal',
      primary: Color(0xFF334155),
      dark: Color(0xFF0F172A),
      soft: Color(0xFFF8FAFC),
    ),
  ];
}
