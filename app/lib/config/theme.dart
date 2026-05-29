import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/util/ui/dynamic_colors.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:yaru/yaru.dart' as yaru;

// =====================================================================
// Velocity — Pro Tool design system
// =====================================================================
// Dark Linear/Raycast-tier aesthetic. Near-black backgrounds, cobalt
// #3366FF single hot accent, JetBrains Mono for numerics, Inter Tight
// for body. Tight corner radius, subtle borders not shadows.
// =====================================================================

// Brand
const Color kVelocityCobalt = Color(0xFF3366FF);
const Color kVelocityCobaltDim = Color(0xFF2952CC);
const Color kVelocityCobaltGlow = Color(0x803366FF);

// Dark surfaces
const Color kSurfaceBase = Color(0xFF0A0B0E);
const Color kSurfaceRaised = Color(0xFF15171C);
const Color kSurfaceElevated = Color(0xFF1C1F26);
const Color kSurfaceHover = Color(0xFF20232B);
const Color kBorderSubtle = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
const Color kBorderStrong = Color(0x1FFFFFFF); // rgba(255,255,255,0.12)
const Color kBorderAccent = Color(0x663366FF); // cobalt 40%

// Text
const Color kTextPrimary = Color(0xFFE8E9ED);
const Color kTextSecondary = Color(0xFF8B8D95);
const Color kTextDim = Color(0xFF5B5E66);
const Color kTextOnAccent = Color(0xFFFFFFFF);

// Status
const Color kStatusGreen = Color(0xFF34C759);
const Color kStatusYellow = Color(0xFFF59E0B);
const Color kStatusRed = Color(0xFFEF4444);

// Geometry
const double kRadiusSm = 6;
const double kRadiusMd = 10;
const double kRadiusLg = 14;
const BorderRadius _br = BorderRadius.all(Radius.circular(kRadiusMd));

double get desktopPaddingFix => checkPlatformIsDesktop() ? 8 : 0;

// Typography
TextTheme _velocityTextTheme(Brightness brightness) {
  final base = brightness == Brightness.dark ? kTextPrimary : const Color(0xFF1C1C1E);
  final secondary = brightness == Brightness.dark ? kTextSecondary : const Color(0xFF6E6E73);

  return TextTheme(
    // Display — for the giant MB/s number
    displayLarge: GoogleFonts.jetBrainsMono(
      fontSize: 64,
      fontWeight: FontWeight.w500,
      color: kVelocityCobalt,
      letterSpacing: -2.0,
      height: 1.0,
    ),
    displayMedium: GoogleFonts.jetBrainsMono(
      fontSize: 48,
      fontWeight: FontWeight.w500,
      color: kVelocityCobalt,
      letterSpacing: -1.5,
      height: 1.0,
    ),
    displaySmall: GoogleFonts.interTight(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: base,
      letterSpacing: -0.5,
      height: 1.1,
    ),
    // Headlines
    headlineLarge: GoogleFonts.interTight(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: base,
      letterSpacing: -0.4,
    ),
    headlineMedium: GoogleFonts.interTight(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: base,
      letterSpacing: -0.3,
    ),
    headlineSmall: GoogleFonts.interTight(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: base,
      letterSpacing: -0.2,
    ),
    // Titles
    titleLarge: GoogleFonts.interTight(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: base,
    ),
    titleMedium: GoogleFonts.interTight(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: base,
    ),
    titleSmall: GoogleFonts.interTight(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: base,
    ),
    // Body
    bodyLarge: GoogleFonts.inter(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: base,
      height: 1.5,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: base,
      height: 1.45,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: secondary,
      height: 1.4,
    ),
    // Labels
    labelLarge: GoogleFonts.interTight(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: base,
      letterSpacing: 0.1,
    ),
    labelMedium: GoogleFonts.jetBrainsMono(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: secondary,
      letterSpacing: 0.4,
    ),
    labelSmall: GoogleFonts.jetBrainsMono(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: kTextDim,
      letterSpacing: 1.6,
    ),
  );
}

ColorScheme _velocityDarkScheme() {
  return const ColorScheme.dark(
    primary: kVelocityCobalt,
    onPrimary: kTextOnAccent,
    primaryContainer: Color(0xFF1A2547),
    onPrimaryContainer: Color(0xFFB3C6FF),
    secondary: kVelocityCobalt,
    onSecondary: kTextOnAccent,
    secondaryContainer: kSurfaceElevated,
    onSecondaryContainer: kTextPrimary,
    tertiary: Color(0xFF6B94FF),
    onTertiary: kTextOnAccent,
    error: kStatusRed,
    onError: Colors.white,
    surface: kSurfaceBase,
    onSurface: kTextPrimary,
    surfaceContainerLowest: kSurfaceBase,
    surfaceContainerLow: kSurfaceRaised,
    surfaceContainer: kSurfaceRaised,
    surfaceContainerHigh: kSurfaceElevated,
    surfaceContainerHighest: kSurfaceHover,
    outline: kBorderStrong,
    outlineVariant: kBorderSubtle,
    surfaceTint: kVelocityCobalt,
  );
}

ColorScheme _velocityLightScheme() {
  // Light mode kept as graceful fallback but not Velocity's primary skin.
  return const ColorScheme.light(
    primary: kVelocityCobalt,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE0EAFF),
    onPrimaryContainer: Color(0xFF0A1F4F),
    secondary: kVelocityCobalt,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF0F2F7),
    onSecondaryContainer: Color(0xFF1C1C1E),
    tertiary: Color(0xFF4F7AE6),
    onTertiary: Colors.white,
    error: kStatusRed,
    onError: Colors.white,
    surface: Color(0xFFFAFAFC),
    onSurface: Color(0xFF1C1C1E),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF6F6F9),
    surfaceContainer: Color(0xFFF0F2F7),
    surfaceContainerHigh: Color(0xFFECEDF2),
    surfaceContainerHighest: Color(0xFFE5E7EC),
    outline: Color(0xFFD1D3D9),
    outlineVariant: Color(0xFFE5E7EC),
    surfaceTint: kVelocityCobalt,
  );
}

ThemeData getTheme(ColorMode colorMode, Brightness brightness, DynamicColors? dynamicColors) {
  if (colorMode == ColorMode.yaru) {
    return _getYaruTheme(brightness);
  }

  final colorScheme = brightness == Brightness.dark ? _velocityDarkScheme() : _velocityLightScheme();
  final textTheme = _velocityTextTheme(brightness);
  final isDark = brightness == Brightness.dark;
  final surfaceCard = isDark ? kSurfaceRaised : const Color(0xFFFFFFFF);
  final border = isDark ? kBorderSubtle : const Color(0xFFE5E7EC);

  final inputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: border),
    borderRadius: _br,
  );
  final inputBorderFocused = OutlineInputBorder(
    borderSide: const BorderSide(color: kVelocityCobalt, width: 1.5),
    borderRadius: _br,
  );

  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    scaffoldBackgroundColor: colorScheme.surface,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    canvasColor: colorScheme.surface,
    dividerColor: border,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,

    // Cards: subtle border, no shadow
    cardTheme: CardThemeData(
      color: surfaceCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadiusLg),
        side: BorderSide(color: border),
      ),
    ),

    // App bar: flush with surface, tight
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textTheme.titleMedium?.color),
      titleTextStyle: textTheme.titleMedium,
      toolbarHeight: 52,
    ),

    // Bottom nav
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kVelocityCobalt.withValues(alpha: 0.15),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: kVelocityCobalt, size: 22);
        }
        return IconThemeData(color: isDark ? kTextSecondary : const Color(0xFF6E6E73), size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return textTheme.labelMedium?.copyWith(
          color: states.contains(WidgetState.selected) ? kVelocityCobalt : (isDark ? kTextSecondary : const Color(0xFF6E6E73)),
          fontSize: 11,
        );
      }),
      height: 64,
    ),

    // List tiles: tight, hover-friendly
    listTileTheme: ListTileThemeData(
      tileColor: Colors.transparent,
      selectedTileColor: kVelocityCobalt.withValues(alpha: 0.12),
      selectedColor: kVelocityCobalt,
      iconColor: isDark ? kTextSecondary : const Color(0xFF6E6E73),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      minVerticalPadding: 8,
      visualDensity: const VisualDensity(horizontal: 0, vertical: -1),
    ),

    // Inputs
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? kSurfaceElevated.withValues(alpha: 0.5) : const Color(0xFFF6F6F9),
      hintStyle: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        color: isDark ? kTextDim : const Color(0xFF8E8E93),
        fontWeight: FontWeight.w400,
      ),
      border: inputBorder,
      focusedBorder: inputBorderFocused,
      enabledBorder: inputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
    ),

    // Buttons — Cobalt primary, ghost secondary
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kVelocityCobalt,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12 + desktopPaddingFix / 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
        textStyle: GoogleFonts.interTight(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kVelocityCobalt,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12 + desktopPaddingFix / 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
        textStyle: GoogleFonts.interTight(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textTheme.bodyMedium?.color,
        side: BorderSide(color: border),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 11 + desktopPaddingFix / 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
        textStyle: GoogleFonts.interTight(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kVelocityCobalt,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10 + desktopPaddingFix / 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
        textStyle: GoogleFonts.interTight(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),

    // Dialog / Bottom sheet
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? kSurfaceRaised : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusLg), side: BorderSide(color: border)),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? kSurfaceRaised : Colors.white,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: isDark ? kSurfaceRaised : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusLg))),
    ),

    // Snackbars
    snackBarTheme: SnackBarThemeData(
      backgroundColor: kSurfaceElevated,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: kTextPrimary),
      actionTextColor: kVelocityCobalt,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
    ),

    // Progress
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: kVelocityCobalt,
      linearMinHeight: 4,
      linearTrackColor: kBorderSubtle,
      circularTrackColor: kBorderSubtle,
    ),

    // Misc
    dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: isDark ? kTextSecondary : const Color(0xFF6E6E73), size: 20),
    chipTheme: ChipThemeData(
      backgroundColor: isDark ? kSurfaceElevated : const Color(0xFFF0F2F7),
      labelStyle: textTheme.labelMedium?.copyWith(color: textTheme.bodyMedium?.color),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
      side: BorderSide(color: border),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : (isDark ? kTextSecondary : const Color(0xFFFFFFFF)),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? kVelocityCobalt : (isDark ? kSurfaceElevated : const Color(0xFFD1D3D9)),
      ),
    ),
  );
}

Future<void> updateSystemOverlayStyle(BuildContext context) async {
  final brightness = Theme.of(context).brightness;
  await updateSystemOverlayStyleWithBrightness(brightness);
}

Future<void> updateSystemOverlayStyleWithBrightness(Brightness brightness) async {
  if (checkPlatform([TargetPlatform.android])) {
    final darkMode = brightness == Brightness.dark;
    final androidSdkInt = RefenaScope.defaultRef.read(deviceInfoProvider).androidSdkInt ?? 0;
    final bool edgeToEdge = androidSdkInt >= 29;

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge); // ignore: unawaited_futures

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.light ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: edgeToEdge ? Colors.transparent : (darkMode ? kSurfaceBase : Colors.white),
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: darkMode ? Brightness.light : Brightness.dark,
      ),
    );
  } else {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: brightness,
        statusBarColor: Colors.transparent,
      ),
    );
  }
}

extension ThemeDataExt on ThemeData {
  Color get cardColorWithElevation {
    return ElevationOverlay.applySurfaceTint(cardColor, colorScheme.surfaceTint, 1);
  }
}

extension ColorSchemeExt on ColorScheme {
  Color get warning => kStatusYellow;
  Color? get secondaryContainerIfDark => brightness == Brightness.dark ? secondaryContainer : null;
  Color? get onSecondaryContainerIfDark => brightness == Brightness.dark ? onSecondaryContainer : null;
}

extension InputDecorationThemeExt on InputDecorationThemeData {
  BorderRadius get borderRadius => _br;
}

// Yaru theme kept intact for Ubuntu users
ThemeData _getYaruTheme(Brightness brightness) {
  final baseTheme = brightness == Brightness.light ? yaru.yaruLight : yaru.yaruDark;
  final colorScheme = baseTheme.colorScheme;

  final lightInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _br,
  );

  final darkInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _br,
  );

  return baseTheme.copyWith(
    navigationBarTheme: colorScheme.brightness == Brightness.dark
        ? NavigationBarThemeData(
            iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)),
          )
        : null,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.secondaryContainer,
      border: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      focusedBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      enabledBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colorScheme.brightness == Brightness.dark ? Colors.white : null,
        padding: checkPlatformIsDesktop() ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: checkPlatformIsDesktop() ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
  );
}
