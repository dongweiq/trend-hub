import 'package:flutter/material.dart';

/// 一套主题色：主色 + 渐变深色 + 浅色底。与 DocVault 保持同一套指纹。
class AppPalette {
  final String key;
  final String name;
  final Color primary;
  final Color primaryDark;
  final Color primarySoft;

  const AppPalette({
    required this.key,
    required this.name,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
  });

  LinearGradient get gradient => LinearGradient(
        colors: [primary, primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

const kAppPalettes = <AppPalette>[
  AppPalette(key: 'blue', name: '靛蓝', primary: Color(0xFF2F6BFF), primaryDark: Color(0xFF1E3A8A), primarySoft: Color(0xFFEAF1FF)),
  AppPalette(key: 'teal', name: '青碧', primary: Color(0xFF0C8C7E), primaryDark: Color(0xFF115E59), primarySoft: Color(0xFFE0F5F1)),
  AppPalette(key: 'violet', name: '紫藤', primary: Color(0xFF7546E8), primaryDark: Color(0xFF4C1D95), primarySoft: Color(0xFFEFE9FF)),
  AppPalette(key: 'rose', name: '玫瑰', primary: Color(0xFFD6336C), primaryDark: Color(0xFF9D174D), primarySoft: Color(0xFFFDE8F0)),
  AppPalette(key: 'amber', name: '琥珀', primary: Color(0xFFC85A12), primaryDark: Color(0xFF7C2D12), primarySoft: Color(0xFFFDF0DE)),
  AppPalette(key: 'slate', name: '石墨', primary: Color(0xFF44546B), primaryDark: Color(0xFF0F172A), primarySoft: Color(0xFFE9EEF6)),
];

class AppColors {
  static AppPalette _active = kAppPalettes.first;

  static AppPalette get palette => _active;

  static void usePalette(String key) {
    _active = kAppPalettes.firstWhere(
      (p) => p.key == key,
      orElse: () => kAppPalettes.first,
    );
  }

  static Color get primary => _active.primary;
  static Color get primaryDark => _active.primaryDark;
  static Color get primarySoft => _active.primarySoft;
  static LinearGradient get gradient => _active.gradient;

  static const bg = Color(0xFFF3F5FA);
  static const surface = Colors.white;
  static const ink = Color(0xFF16202E);
  static const sub = Color(0xFF5C687B);
  static const faint = Color(0xFF8D98AB);
  static const line = Color(0xFFE6EAF1);
  static const soft = Color(0xFFF1F4F9);

  static const green = Color(0xFF0E8A60);
  static const greenSoft = Color(0xFFE3F6EE);
  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFEF1D9);
  static const red = Color(0xFFC92A2A);
  static const redSoft = Color(0xFFFDECEC);
}

class StatusStyle {
  final Color fg;
  final Color bg;
  const StatusStyle(this.fg, this.bg);
}

StatusStyle statusStyle(String status) {
  switch (status) {
    case 'writing':
      return StatusStyle(AppColors.primary, AppColors.primarySoft);
    case 'done':
      return const StatusStyle(AppColors.green, AppColors.greenSoft);
    default:
      return const StatusStyle(AppColors.amber, AppColors.amberSoft);
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.primary,
    surface: Colors.white,
    onSurface: AppColors.ink,
    error: AppColors.red,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
  );

  final tt = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamilyFallback: const ['Microsoft YaHei UI', 'PingFang SC', 'Noto Sans CJK SC', 'sans-serif'],
    textTheme: tt,
    splashFactory: InkRipple.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primary.withOpacity(0.18),
      selectionHandleColor: AppColors.primary,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(3),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) || states.contains(WidgetState.dragged)) {
          return AppColors.faint.withOpacity(0.6);
        }
        return AppColors.faint.withOpacity(0.32);
      }),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2333),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: tt.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
      contentTextStyle: tt.bodyMedium?.copyWith(fontSize: 13.5, color: AppColors.sub, height: 1.6),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF1B2333),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13, decoration: TextDecoration.none),
      behavior: SnackBarBehavior.floating,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.all(16),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
      textStyle: const TextStyle(fontSize: 13, color: AppColors.ink, fontWeight: FontWeight.w500),
    ),
  );
}
