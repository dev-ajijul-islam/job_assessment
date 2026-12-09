import 'package:material_ui/material_ui.dart';

/// Design tokens for Notice 101 using the brief's suggested palette:
/// `#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`.
abstract final class AppColors {
  static const Color primary = Color(0xFF0891B2);
  static const Color primaryTint = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightMuted = Color(0xFF64748B);
  static const Color lightSkeletonBase = Color(0xFFE2E8F0);
  static const Color lightSkeletonHighlight = Color(0xFFF1F5F9);
  static const Color lightErrorTint = Color(0xFFFDECEC);

  static const Color darkBackground = Color(0xFF09161D);
  static const Color darkSurface = Color(0xFF0F2530);
  static const Color darkUnreadSurface = Color(0xFF133342);
  static const Color darkBorder = Color(0xFF1E3A4A);
  static const Color darkMuted = Color(0xFF94A3B8);
  static const Color darkSkeletonBase = Color(0xFF16303E);
  static const Color darkSkeletonHighlight = Color(0xFF1F4152);
  static const Color darkErrorTint = Color(0xFF3A1B1E);
}

/// Consistent spacing scale used across the application.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Custom semantic theme extension for Notice 101 cards and states.
@immutable
class NoticeThemeExtension extends ThemeExtension<NoticeThemeExtension> {
  const NoticeThemeExtension({
    required this.unreadCardBg,
    required this.unreadBorder,
    required this.readCardBg,
    required this.readBorder,
    required this.mutedText,
    required this.badgeBg,
    required this.badgeText,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.errorCircleBg,
    required this.emptyCircleBg,
  });

  final Color unreadCardBg;
  final Color unreadBorder;
  final Color readCardBg;
  final Color readBorder;
  final Color mutedText;
  final Color badgeBg;
  final Color badgeText;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color errorCircleBg;
  final Color emptyCircleBg;

  static const light = NoticeThemeExtension(
    unreadCardBg: AppColors.primaryTint,
    unreadBorder: Color(0xFFB6E4F0),
    readCardBg: AppColors.lightSurface,
    readBorder: AppColors.lightBorder,
    mutedText: AppColors.lightMuted,
    badgeBg: AppColors.primary,
    badgeText: Colors.white,
    skeletonBase: AppColors.lightSkeletonBase,
    skeletonHighlight: AppColors.lightSkeletonHighlight,
    errorCircleBg: AppColors.lightErrorTint,
    emptyCircleBg: AppColors.primaryTint,
  );

  static const dark = NoticeThemeExtension(
    unreadCardBg: AppColors.darkUnreadSurface,
    unreadBorder: Color(0xFF1F5368),
    readCardBg: AppColors.darkSurface,
    readBorder: AppColors.darkBorder,
    mutedText: AppColors.darkMuted,
    badgeBg: AppColors.primary,
    badgeText: Colors.white,
    skeletonBase: AppColors.darkSkeletonBase,
    skeletonHighlight: AppColors.darkSkeletonHighlight,
    errorCircleBg: AppColors.darkErrorTint,
    emptyCircleBg: AppColors.darkUnreadSurface,
  );

  @override
  NoticeThemeExtension copyWith({
    Color? unreadCardBg,
    Color? unreadBorder,
    Color? readCardBg,
    Color? readBorder,
    Color? mutedText,
    Color? badgeBg,
    Color? badgeText,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? errorCircleBg,
    Color? emptyCircleBg,
  }) {
    return NoticeThemeExtension(
      unreadCardBg: unreadCardBg ?? this.unreadCardBg,
      unreadBorder: unreadBorder ?? this.unreadBorder,
      readCardBg: readCardBg ?? this.readCardBg,
      readBorder: readBorder ?? this.readBorder,
      mutedText: mutedText ?? this.mutedText,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      errorCircleBg: errorCircleBg ?? this.errorCircleBg,
      emptyCircleBg: emptyCircleBg ?? this.emptyCircleBg,
    );
  }

  @override
  NoticeThemeExtension lerp(
    covariant ThemeExtension<NoticeThemeExtension>? other,
    double t,
  ) {
    if (other is! NoticeThemeExtension) return this;
    return NoticeThemeExtension(
      unreadCardBg: Color.lerp(unreadCardBg, other.unreadCardBg, t)!,
      unreadBorder: Color.lerp(unreadBorder, other.unreadBorder, t)!,
      readCardBg: Color.lerp(readCardBg, other.readCardBg, t)!,
      readBorder: Color.lerp(readBorder, other.readBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      errorCircleBg: Color.lerp(errorCircleBg, other.errorCircleBg, t)!,
      emptyCircleBg: Color.lerp(emptyCircleBg, other.emptyCircleBg, t)!,
    );
  }
}

/// Builds light and dark [ThemeData] for Notice 101.
abstract final class AppTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryTint,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.ink,
      onSecondary: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.ink,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(color: Colors.white),
        actionTextColor: AppColors.primaryTint,
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      extensions: const [NoticeThemeExtension.light],
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.darkUnreadSurface,
      onPrimaryContainer: AppColors.primaryTint,
      secondary: AppColors.primaryTint,
      onSecondary: AppColors.ink,
      surface: AppColors.darkSurface,
      onSurface: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.darkSurface,
        contentTextStyle: TextStyle(color: Colors.white),
        actionTextColor: AppColors.primaryTint,
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      extensions: const [NoticeThemeExtension.dark],
    );
  }
}
