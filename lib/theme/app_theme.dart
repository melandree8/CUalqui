import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Paleta oficial de PaySpeaker. Ninguna pantalla debe declarar colores propios.
class AppColors {
  AppColors._();

  static const background = Color(0xFFF8FAF9);
  static const footerBg = Color(0xFFF0F5F2);
  static const surface = Color(0xFFFFFFFF);

  static const primaryGreen = Color(0xFF0E7C5B);
  static const darkGreen = Color(0xFF0F291E);
  static const softMintBg = Color(0xFFF3F7F5);
  static const softMintBorder = Color(0xFFE2EAE6);
  static const cardBorder = Color(0xFFE2EAE6);
  static const textGrey = Color(0xFF5E7268);

  static const hintGrey = Color(0xFF9AA5A1);
  static const tagGreyBg = Color(0xFFEDF2EF);
  static const mutedBg = Color(0xFFF3F6F4);
  static const progressBg = Color(0xFFE0E8E4);
  static const inactiveDot = Color(0xFFD5DDD9);
  static const barMint = Color(0xFF9AE6C2);

  static const dangerRed = Color(0xFFB33225);
  static const warning = Color(0xFFE08A00);
}

class AppRadius {
  AppRadius._();

  static const double card = 16;
  static const double featured = 20;
  static const double input = 14;
  static const double button = 14;
  static const double chip = 12;
  static const double inner = 12;
  static const double pill = 24;

  static const cardRadius = BorderRadius.all(Radius.circular(card));
  static const featuredRadius = BorderRadius.all(Radius.circular(featured));
  static const inputRadius = BorderRadius.all(Radius.circular(input));
  static const buttonRadius = BorderRadius.all(Radius.circular(button));
  static const chipRadius = BorderRadius.all(Radius.circular(chip));
  static const innerRadius = BorderRadius.all(Radius.circular(inner));
  static const pillRadius = BorderRadius.all(Radius.circular(pill));
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final bool isDark;
  final Color background;
  final Color card;
  final Color surfaceMuted;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color hairline;
  final Color featuredBorder;
  final Color accentSoft;
  final Color hint;
  final Color danger;
  final Color onAccent;

  const AppPalette({
    required this.isDark,
    required this.background,
    required this.card,
    required this.surfaceMuted,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.hairline,
    required this.featuredBorder,
    required this.accentSoft,
    required this.hint,
    required this.danger,
    required this.onAccent,
  });

  static const light = AppPalette(
    isDark: false,
    background: Color(0xFFF8FAF9),
    card: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3F7F5),
    text: Color(0xFF0F291E),
    textMuted: Color(0xFF5E7268),
    accent: Color(0xFF0E7C5B),
    hairline: Color(0xFFE2EAE6),
    featuredBorder: Color(0x1F0F291E),
    accentSoft: Color(0x1F0E7C5B),
    hint: Color(0xFF8A9B93),
    danger: Color(0xFFB33225),
    onAccent: Color(0xFFFFFFFF),
  );

  static const dark = AppPalette(
    isDark: true,
    background: Color(0xFF0D110F),
    card: Color(0xFF161B18),
    surfaceMuted: Color(0xFF1E2521),
    text: Color(0xFFF1F5F3),
    textMuted: Color(0xFF9AADA4),
    accent: Color(0xFF22C58B),
    hairline: Color(0xFF2A322E),
    featuredBorder: Color(0x26F1F5F3),
    accentSoft: Color(0x2922C58B),
    hint: Color(0xFF7D8F86),
    danger: Color(0xFFE05A4F),
    onAccent: Color(0xFF06281C),
  );

  BoxDecoration featuredCard() => BoxDecoration(
        color: card,
        borderRadius: AppRadius.featuredRadius,
        border: Border.all(color: featuredBorder, width: 1),
      );

  BoxDecoration innerWell() => BoxDecoration(
        color: surfaceMuted,
        borderRadius: AppRadius.innerRadius,
      );

  BoxDecoration listCard() => BoxDecoration(
        color: card,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: hairline, width: 1),
      );

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? background,
    Color? card,
    Color? surfaceMuted,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? hairline,
    Color? featuredBorder,
    Color? accentSoft,
    Color? hint,
    Color? danger,
    Color? onAccent,
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      card: card ?? this.card,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      hairline: hairline ?? this.hairline,
      featuredBorder: featuredBorder ?? this.featuredBorder,
      accentSoft: accentSoft ?? this.accentSoft,
      hint: hint ?? this.hint,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      featuredBorder: Color.lerp(featuredBorder, other.featuredBorder, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

extension PaySpeakerThemeX on BuildContext {
  AppPalette get ps => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Degradado vidrio esmeralda del branding. Solo en hero cards y CTAs.
class AppGradients {
  AppGradients._();

  static const on = Color(0xFFF7FFFB);
  static const onMuted = Color(0xD6E8F6EE);
  static const frostInk = Color(0xFF0F291E);

  /// Jade → bosque → menta helada, en diagonal como la referencia.
  static const hero = LinearGradient(
    begin: Alignment(-1.05, 0.42),
    end: Alignment(1.05, -0.28),
    colors: [
      Color(0xFF1ED87A),
      Color(0xFF0E9A5C),
      Color(0xFF0A3D2C),
      Color(0xFF071912),
      Color(0xFF4E9B7A),
      Color(0xFFB7E8D0),
      Color(0xFFEAF8F1),
    ],
    stops: [0.0, 0.16, 0.36, 0.50, 0.68, 0.86, 1.0],
  );

  static const button = LinearGradient(
    begin: Alignment(-1.0, 0.3),
    end: Alignment(1.0, -0.25),
    colors: [
      Color(0xFF18D078),
      Color(0xFF0B6A48),
      Color(0xFF0A2418),
      Color(0xFF6EC8A6),
    ],
    stops: [0.0, 0.34, 0.58, 1.0],
  );

  static const badge = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [
      Color(0xFF12B76A),
      Color(0xFF08392A),
      Color(0xFFA8E6CC),
    ],
    stops: [0.0, 0.48, 1.0],
  );

  static const sheen = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0x52FFFFFF),
      Color(0x14FFFFFF),
      Color(0x00000000),
      Color(0x33000000),
    ],
    stops: [0.0, 0.22, 0.55, 1.0],
  );

  static List<BoxShadow> get glow => [
        BoxShadow(
          color: const Color(0xFF0E7C5B).withValues(alpha: 0.32),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];

  static BoxDecoration innerWell() => BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: AppRadius.innerRadius,
      );
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 22;
  static const double xxl = 28;

  /// Margen lateral estándar de todas las pantallas.
  static const double screenH = 20;

  static const screenPadding = EdgeInsets.fromLTRB(screenH, 16, screenH, 28);
  static const cardPadding = EdgeInsets.all(lg);
  static const featuredPadding = EdgeInsets.all(18);
  static const tilePadding = EdgeInsets.symmetric(horizontal: 14, vertical: 12);

  static const double buttonHeight = 54;
  static const double secondaryButtonHeight = 50;
  static const double maxButtonWidth = 300;
}

class AppShadows {
  AppShadows._();

  static final subtle = [
    BoxShadow(
      color: AppColors.darkGreen.withValues(alpha: 0.10),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static final soft = [
    BoxShadow(
      color: AppColors.darkGreen.withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

class AppTextStyles {
  AppTextStyles._();

  static const display = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
    letterSpacing: -0.5,
  );
  static const screenTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const headline = TextStyle(
    fontSize: 23,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const appBarTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const itemTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.darkGreen,
  );
  static const label = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppColors.darkGreen,
  );
  static const body = TextStyle(
    fontSize: 14,
    color: AppColors.textGrey,
    height: 1.4,
  );
  static const bodySmall = TextStyle(
    fontSize: 13,
    color: AppColors.textGrey,
    height: 1.35,
  );
  static const caption = TextStyle(
    fontSize: 12,
    color: AppColors.textGrey,
  );
  static const overline = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.bold,
    color: AppColors.textGrey,
    letterSpacing: 0.5,
  );
  static const link = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryGreen,
  );
  static const amount = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryGreen,
  );
  static const button = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
}

class AppDecorations {
  AppDecorations._();

  /// Tarjeta estándar blanca (radio 16).
  static BoxDecoration card({Color borderColor = AppColors.cardBorder}) => BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: borderColor, width: 1.4),
      );

  /// Contenedor destacado blanco con sombra sutil (radio 20).
  static BoxDecoration featured({Color borderColor = AppColors.cardBorder, double borderWidth = 1.4}) =>
      BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.featuredRadius,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: AppShadows.subtle,
      );

  /// Contenedor destacado menta (radio 20).
  static BoxDecoration mint() => BoxDecoration(
        color: AppColors.softMintBg,
        borderRadius: AppRadius.featuredRadius,
        border: Border.all(color: AppColors.softMintBorder, width: 1.5),
      );

  /// Caja de input (radio 14).
  static BoxDecoration input() => BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.inputRadius,
        border: Border.all(color: AppColors.cardBorder, width: 1.4),
      );

  static BoxDecoration iconBadge() => BoxDecoration(
        color: AppColors.softMintBg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.softMintBorder, width: 1.6),
      );
}

class AppButtonStyles {
  AppButtonStyles._();

  static final primary = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryGreen,
    foregroundColor: Colors.white,
    disabledBackgroundColor: AppColors.progressBg,
    disabledForegroundColor: AppColors.hintGrey,
    elevation: 0,
    minimumSize: const Size(0, AppSpacing.buttonHeight),
    textStyle: AppTextStyles.button,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
  );

  static final danger = ElevatedButton.styleFrom(
    backgroundColor: AppColors.dangerRed,
    foregroundColor: Colors.white,
    elevation: 0,
    minimumSize: const Size(0, 52),
    textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
  );

  static final outlined = OutlinedButton.styleFrom(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.darkGreen,
    side: const BorderSide(color: AppColors.cardBorder, width: 1.4),
    minimumSize: const Size(0, AppSpacing.secondaryButtonHeight),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
  );

  static final mintOutlined = OutlinedButton.styleFrom(
    backgroundColor: AppColors.softMintBg,
    foregroundColor: AppColors.darkGreen,
    side: const BorderSide(color: AppColors.softMintBorder, width: 1.4),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(AppPalette.light, Brightness.light);
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static SystemUiOverlayStyle overlayFor(AppPalette palette) {
    final lightIcons = !palette.isDark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: lightIcons ? Brightness.dark : Brightness.light,
      statusBarBrightness: lightIcons ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: palette.card,
      systemNavigationBarIconBrightness: lightIcons ? Brightness.dark : Brightness.light,
      systemNavigationBarDividerColor: palette.hairline,
    );
  }

  static const systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.surface,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: AppColors.cardBorder,
  );

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        primary: palette.accent,
        surface: palette.background,
        onSurface: palette.text,
        onPrimary: palette.onAccent,
        error: palette.danger,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: palette.background,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      splashFactory: InkRipple.splashFactory,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.appBarTitle.copyWith(color: palette.text),
        systemOverlayStyle: overlayFor(palette),
        iconTheme: IconThemeData(color: palette.text),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(color: palette.hairline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.featuredRadius),
        titleTextStyle: AppTextStyles.cardTitle.copyWith(color: palette.text),
        contentTextStyle: AppTextStyles.body.copyWith(color: palette.textMuted),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.textMuted,
        textColor: palette.text,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: palette.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: palette.card,
        indicatorColor: palette.accentSoft,
        surfaceTintColor: Colors.transparent,
        overlayColor: WidgetStatePropertyAll(palette.accent.withValues(alpha: 0.08)),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? palette.accent : palette.textMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.accent : palette.textMuted,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: AppButtonStyles.primary.copyWith(
          backgroundColor: WidgetStatePropertyAll(palette.accent),
          foregroundColor: WidgetStatePropertyAll(palette.onAccent),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: AppButtonStyles.outlined.copyWith(
          backgroundColor: WidgetStatePropertyAll(palette.card),
          foregroundColor: WidgetStatePropertyAll(palette.text),
          side: WidgetStatePropertyAll(BorderSide(color: palette.hairline, width: 1)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          textStyle: AppTextStyles.link.copyWith(color: palette.accent),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        hintStyle: TextStyle(color: palette.hint),
        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: palette.hairline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: palette.hairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? palette.onAccent : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? palette.accent : null,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.accent,
        inactiveTrackColor: palette.hairline,
        thumbColor: palette.accent,
      ),
      dividerTheme: DividerThemeData(color: palette.hairline, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.text,
        contentTextStyle: TextStyle(color: palette.card),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chipRadius),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
    );
  }
}
