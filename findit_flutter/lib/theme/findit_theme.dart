// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic color tokens for the FindIt campus bulletin aesthetic.
@immutable
class FindItColors extends ThemeExtension<FindItColors> {
  const FindItColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.divider,
    required this.ink,
    required this.inkMuted,
    required this.lostAccent,
    required this.lostBg,
    required this.lostBorder,
    required this.lostFg,
    required this.foundAccent,
    required this.foundBg,
    required this.foundBorder,
    required this.foundFg,
    required this.openBg,
    required this.openBorder,
    required this.openFg,
    required this.recoveredBg,
    required this.recoveredBorder,
    required this.recoveredFg,
    required this.onAccent,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color divider;
  final Color ink;
  final Color inkMuted;
  final Color lostAccent;
  final Color lostBg;
  final Color lostBorder;
  final Color lostFg;
  final Color foundAccent;
  final Color foundBg;
  final Color foundBorder;
  final Color foundFg;
  final Color openBg;
  final Color openBorder;
  final Color openFg;
  final Color recoveredBg;
  final Color recoveredBorder;
  final Color recoveredFg;
  final Color onAccent;

  static const light = FindItColors(
    canvas: Color(0xFFF5F2EC),
    surface: Color(0xFFFFFDF9),
    surfaceSubtle: Color(0xFFEEE9DF),
    border: Color(0xFFDAD2C4),
    divider: Color(0xFFE6DFD2),
    ink: Color(0xFF1B2A26),
    inkMuted: Color(0xFF5D574E),
    lostAccent: Color(0xFFC2412D),
    lostBg: Color(0xFFFDEBE7),
    lostBorder: Color(0xFFF0B7AC),
    lostFg: Color(0xFF8F2617),
    foundAccent: Color(0xFF0F6E6E),
    foundBg: Color(0xFFE2F3F2),
    foundBorder: Color(0xFF9BD0CE),
    foundFg: Color(0xFF094A4A),
    openBg: Color(0xFFFDF2DB),
    openBorder: Color(0xFFE8C987),
    openFg: Color(0xFF7A4704),
    recoveredBg: Color(0xFFE6F3EA),
    recoveredBorder: Color(0xFFA6D4B6),
    recoveredFg: Color(0xFF1C4C2E),
    onAccent: Color(0xFFFFFFFF),
  );

  static const dark = FindItColors(
    canvas: Color(0xFF121615),
    surface: Color(0xFF1A201E),
    surfaceSubtle: Color(0xFF222927),
    border: Color(0xFF313B38),
    divider: Color(0xFF28302E),
    ink: Color(0xFFF2EDE4),
    inkMuted: Color(0xFFAFA89B),
    lostAccent: Color(0xFFD95843),
    lostBg: Color(0xFF3B1D18),
    lostBorder: Color(0xFF6B3127),
    lostFg: Color(0xFFFF9B88),
    foundAccent: Color(0xFF1F8F8C),
    foundBg: Color(0xFF123332),
    foundBorder: Color(0xFF245D5B),
    foundFg: Color(0xFF72DCD9),
    openBg: Color(0xFF382A12),
    openBorder: Color(0xFF6A4E1E),
    openFg: Color(0xFFF5C46E),
    recoveredBg: Color(0xFF153322),
    recoveredBorder: Color(0xFF275E3E),
    recoveredFg: Color(0xFF81DA9F),
    onAccent: Color(0xFFFFFFFF),
  );

  static FindItColors of(BuildContext context) {
    final ext = Theme.of(context).extension<FindItColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  FindItColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? border,
    Color? divider,
    Color? ink,
    Color? inkMuted,
    Color? lostAccent,
    Color? lostBg,
    Color? lostBorder,
    Color? lostFg,
    Color? foundAccent,
    Color? foundBg,
    Color? foundBorder,
    Color? foundFg,
    Color? openBg,
    Color? openBorder,
    Color? openFg,
    Color? recoveredBg,
    Color? recoveredBorder,
    Color? recoveredFg,
    Color? onAccent,
  }) {
    return FindItColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      lostAccent: lostAccent ?? this.lostAccent,
      lostBg: lostBg ?? this.lostBg,
      lostBorder: lostBorder ?? this.lostBorder,
      lostFg: lostFg ?? this.lostFg,
      foundAccent: foundAccent ?? this.foundAccent,
      foundBg: foundBg ?? this.foundBg,
      foundBorder: foundBorder ?? this.foundBorder,
      foundFg: foundFg ?? this.foundFg,
      openBg: openBg ?? this.openBg,
      openBorder: openBorder ?? this.openBorder,
      openFg: openFg ?? this.openFg,
      recoveredBg: recoveredBg ?? this.recoveredBg,
      recoveredBorder: recoveredBorder ?? this.recoveredBorder,
      recoveredFg: recoveredFg ?? this.recoveredFg,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  FindItColors lerp(ThemeExtension<FindItColors>? other, double t) {
    if (other is! FindItColors) return this;
    return FindItColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      lostAccent: Color.lerp(lostAccent, other.lostAccent, t)!,
      lostBg: Color.lerp(lostBg, other.lostBg, t)!,
      lostBorder: Color.lerp(lostBorder, other.lostBorder, t)!,
      lostFg: Color.lerp(lostFg, other.lostFg, t)!,
      foundAccent: Color.lerp(foundAccent, other.foundAccent, t)!,
      foundBg: Color.lerp(foundBg, other.foundBg, t)!,
      foundBorder: Color.lerp(foundBorder, other.foundBorder, t)!,
      foundFg: Color.lerp(foundFg, other.foundFg, t)!,
      openBg: Color.lerp(openBg, other.openBg, t)!,
      openBorder: Color.lerp(openBorder, other.openBorder, t)!,
      openFg: Color.lerp(openFg, other.openFg, t)!,
      recoveredBg: Color.lerp(recoveredBg, other.recoveredBg, t)!,
      recoveredBorder: Color.lerp(recoveredBorder, other.recoveredBorder, t)!,
      recoveredFg: Color.lerp(recoveredFg, other.recoveredFg, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

/// Builds the cohesive FindIt [ThemeData] for [brightness].
abstract final class FindItTheme {
  static ThemeData build(Brightness brightness) {
    final palette = brightness == Brightness.dark
        ? FindItColors.dark
        : FindItColors.light;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.foundAccent,
      brightness: brightness,
      primary: palette.ink,
      onPrimary: palette.surface,
      secondary: palette.foundAccent,
      onSecondary: palette.onAccent,
      surface: palette.surface,
      onSurface: palette.ink,
      error: palette.lostAccent,
      onError: palette.onAccent,
      errorContainer: palette.lostBg,
      onErrorContainer: palette.lostFg,
    );

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      brightness == Brightness.dark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    );

    final textTheme = baseTextTheme
        .copyWith(
          headlineSmall: GoogleFonts.fraunces(
            textStyle: baseTextTheme.headlineSmall,
            fontWeight: FontWeight.w600,
            color: palette.ink,
            letterSpacing: -0.4,
          ),
          titleLarge: GoogleFonts.fraunces(
            textStyle: baseTextTheme.titleLarge,
            fontWeight: FontWeight.w600,
            color: palette.ink,
            letterSpacing: -0.25,
          ),
          titleMedium: GoogleFonts.fraunces(
            textStyle: baseTextTheme.titleMedium,
            fontWeight: FontWeight.w600,
            color: palette.ink,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(
            color: palette.ink,
            height: 1.45,
          ),
          bodySmall: baseTextTheme.bodySmall?.copyWith(
            color: palette.inkMuted,
            height: 1.4,
          ),
          labelSmall: GoogleFonts.ibmPlexMono(
            textStyle: baseTextTheme.labelSmall,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        )
        .apply(bodyColor: palette.ink, displayColor: palette.ink);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: palette.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: TextStyle(color: palette.inkMuted),
        labelStyle: TextStyle(color: palette.inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: palette.foundAccent, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: palette.lostAccent),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: palette.lostAccent, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.surface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerColor: palette.divider,
    );
  }
}

/// Formats a timestamp into a compact, readable local string without extra packages.
String formatItemTimestamp(DateTime dateTime) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final local = dateTime.toLocal();
  final month = months[local.month - 1];
  final hour24 = local.hour;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
  final minute = local.minute.toString().padLeft(2, '0');
  return '$month ${local.day}, ${local.year} · $hour12:$minute $period';
}

/// Produces a concise human-readable message for API or network exceptions.
String formatErrorMessage(Object error) {
  final raw = error.toString().trim();
  if (raw.isEmpty) {
    return 'Something went wrong while contacting the server.';
  }
  return raw;
}
