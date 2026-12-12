import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/theme/app_theme.dart';

abstract final class _Palette {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const stone100 = Color(0xFFFCFCFA);
  static const stone200 = Color(0xFFF0F0EC);
  static const stone300 = Color(0xFFEDEDEA);
  static const stone400 = Color(0xFFE4E3E0);
  static const stone500 = Color(0xFFDBDBD6);
  static const stone550 = Color(0xFFD6D6D0);
  static const stone600 = Color(0xFFCBCBC5);
  static const stone800 = Color(0xFF5E5E5B);
  static const stone1000 = Color(0xFF171614);
  static const ink100 = Color(0xFFF1F1F3);
  static const ink200 = Color(0xFFC9CBD2);
  static const ink300 = Color(0xFFA3A6AF);
  static const ink500 = Color(0xFF474A54);
  static const ink600 = Color(0xFF3A3D47);
  static const ink650 = Color(0xFF3A3D45);
  static const ink700 = Color(0xFF33363E);
  static const ink750 = Color(0xFF2A2C32);
  static const ink800 = Color(0xFF24262C);
  static const ink900 = Color(0xFF1C1D21);
  static const ink1000 = Color(0xFF141518);
  static const stoneAlpha30 = Color.fromRGBO(18, 18, 16, 0.3);
  static const stoneAlpha40 = Color.fromRGBO(18, 18, 16, 0.4);
  static const stoneAlpha60 = Color.fromRGBO(18, 18, 16, 0.6);
  static const flame200 = Color(0xFFE8693F);
  static const flame300 = Color(0xFFCC3F1C);
  static const error100 = Color(0xFFFF8FA3);
  static const error200 = Color(0xFFA8182A);
  static const success100 = Color(0xFF6FD39A);
  static const success200 = Color(0xFF1F7A45);
  static const park100 = Color(0xFFD5E3C8);
  static const park200 = Color(0xFF25362A);
  static const water100 = Color(0xFFC9DDE6);
  static const water200 = Color(0xFF1F3A4D);
}

const _lightColors = AppColorsTheme(
  background: _Palette.stone200,
  surface: _Palette.white,
  surfaceMuted: _Palette.stone300,
  foreground: _Palette.stone1000,
  foregroundMuted: _Palette.stone800,
  border: _Palette.stone400,
  action: _Palette.stone1000,
  onAction: _Palette.white,
  accent: _Palette.stone1000,
  onAccent: _Palette.white,
  favorite: _Palette.flame300,
  error: _Palette.error200,
  success: _Palette.success200,
  focus: _Palette.stone1000,
  inverse: _Palette.stone1000,
  onInverse: _Palette.stone200,
  scrim: _Palette.stoneAlpha60,
  onMedia: _Palette.white,
  mediaBackground: _Palette.black,
  mediaButton: _Palette.stoneAlpha30,
  mediaLabel: _Palette.stoneAlpha40,
  mapLand: _Palette.stone300,
  mapRoad: _Palette.stone100,
  mapPark: _Palette.park100,
  mapWater: _Palette.water100,
  mapBuilding: _Palette.stone500,
  mapRoadMajor: _Palette.white,
  mapBuildingTall: _Palette.stone600,
  navBar: _Palette.stone1000,
  onNavBar: _Palette.stone550,
  navBarSelected: _Palette.stone200,
  onNavBarSelected: _Palette.stone1000,
);

const _darkColors = AppColorsTheme(
  background: _Palette.ink1000,
  surface: _Palette.ink800,
  surfaceMuted: _Palette.ink700,
  foreground: _Palette.ink100,
  foregroundMuted: _Palette.ink300,
  border: _Palette.ink600,
  action: _Palette.ink100,
  onAction: _Palette.ink1000,
  accent: _Palette.flame200,
  onAccent: _Palette.white,
  favorite: _Palette.flame200,
  error: _Palette.error100,
  success: _Palette.success100,
  focus: _Palette.ink100,
  inverse: _Palette.ink100,
  onInverse: _Palette.ink800,
  scrim: _Palette.stoneAlpha60,
  onMedia: _Palette.white,
  mediaBackground: _Palette.black,
  mediaButton: _Palette.stoneAlpha30,
  mediaLabel: _Palette.stoneAlpha40,
  mapLand: _Palette.ink900,
  mapRoad: _Palette.ink750,
  mapPark: _Palette.park200,
  mapWater: _Palette.water200,
  mapBuilding: _Palette.ink650,
  mapRoadMajor: _Palette.ink700,
  mapBuildingTall: _Palette.ink500,
  navBar: _Palette.ink600,
  onNavBar: _Palette.ink200,
  navBarSelected: _Palette.ink100,
  onNavBarSelected: _Palette.ink1000,
);

const _fontFamily = 'InstrumentSans';
const _tabularFigures = [FontFeature.tabularFigures()];

const _textStyles = AppTextStylesTheme(
  h1: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.64,
  ),
  h2: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.22,
  ),
  h3: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
  ),
  b1: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  ),
  b2: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  ),
  b3: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  ),
  l1: TextStyle(
    fontFamily: _fontFamily,
    fontFeatures: _tabularFigures,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  ),
);

const _spacing = AppSpacingTheme(
  spacing3xs: 2,
  spacing2xs: 4,
  spacingXs: 8,
  spacingS: 12,
  spacingM: 16,
  spacingL: 20,
  spacingXl: 24,
  spacing2xl: 32,
  spacing3xl: 40,
  spacing4xl: 48,
);

const _radius = AppRadiusTheme(
  none: 0,
  rXs: 8,
  rS: 12,
  rM: 20,
  rL: 28,
  full: 999,
);

const _stroke = AppStrokeTheme(strokeS: 1, strokeM: 2, strokeL: 3);

const _opacity = AppOpacityTheme(
  stateHover: 0.08,
  stateFocus: 0.10,
  statePressed: 0.10,
  stateDragged: 0.16,
  disabledContent: 0.38,
  disabledContainer: 0.12,
);

const _lightShadows = AppShadowsTheme(
  float: [
    BoxShadow(color: Color(0x14121210), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(
      color: Color(0x40121210),
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: -6,
    ),
  ],
  focusRing: [
    BoxShadow(color: _Palette.stone1000, spreadRadius: 4),
    BoxShadow(color: _Palette.stone200, spreadRadius: 2),
  ],
);

const _darkShadows = AppShadowsTheme(
  float: [
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(
      color: Color(0xB3000000),
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: -6,
    ),
  ],
  focusRing: [
    BoxShadow(color: _Palette.ink100, spreadRadius: 4),
    BoxShadow(color: _Palette.ink1000, spreadRadius: 2),
  ],
);

const _lightAppTheme = AppTheme(
  colors: _lightColors,
  textStyles: _textStyles,
  spacing: _spacing,
  radius: _radius,
  stroke: _stroke,
  shadows: _lightShadows,
  opacity: _opacity,
);

const _darkAppTheme = AppTheme(
  colors: _darkColors,
  textStyles: _textStyles,
  spacing: _spacing,
  radius: _radius,
  stroke: _stroke,
  shadows: _darkShadows,
  opacity: _opacity,
);

final lightTheme = _buildTheme(Brightness.light, _lightAppTheme);
final darkTheme = _buildTheme(Brightness.dark, _darkAppTheme);

const _controlHeight = 56.0;
const _outlineWidth = 1.5;

ThemeData _buildTheme(Brightness brightness, AppTheme appTheme) {
  final colorScheme = _colorScheme(brightness, appTheme.colors);
  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: appTheme.colors.background,
    fontFamily: _fontFamily,
    textTheme: _textTheme(appTheme.textStyles).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    appBarTheme: _appBarTheme(appTheme),
    filledButtonTheme: FilledButtonThemeData(style: _buttonStyle(appTheme)),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _buttonStyle(appTheme).copyWith(
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            width: _outlineWidth,
            color: states.contains(WidgetState.disabled)
                ? appTheme.colors.action.withValues(
                    alpha: appTheme.opacity.disabledContent,
                  )
                : appTheme.colors.action,
          ),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: appTheme.colors.action,
        textStyle: appTheme.textStyles.l1,
        shape: const StadiumBorder(),
      ),
    ),
    segmentedButtonTheme: _segmentedButtonTheme(appTheme),
    inputDecorationTheme: _inputTheme(appTheme),
    extensions: [appTheme],
  );
}

AppBarTheme _appBarTheme(AppTheme t) => AppBarTheme(
  centerTitle: true,
  backgroundColor: t.colors.background,
  foregroundColor: t.colors.foreground,
  surfaceTintColor: Colors.transparent,
  scrolledUnderElevation: 0,
  // Sinon calculé depuis le fond de l'AppBar : faux pour une AppBar transparente.
  systemOverlayStyle: t.colors.background.computeLuminance() > 0.5
      ? SystemUiOverlayStyle.dark
      : SystemUiOverlayStyle.light,
  titleTextStyle: t.textStyles.h3.copyWith(color: t.colors.foreground),
);

ButtonStyle _buttonStyle(AppTheme t) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(
    Size(_controlHeight, _controlHeight),
  ),
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: t.spacing.spacingXl),
  ),
  shape: const WidgetStatePropertyAll(StadiumBorder()),
  textStyle: WidgetStatePropertyAll(
    t.textStyles.b1.copyWith(fontWeight: FontWeight.w600),
  ),
);

// Segment choisi en `action` (comme une pastille choisie), les autres sur `surface`.
SegmentedButtonThemeData _segmentedButtonTheme(AppTheme t) =>
    SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        textStyle: WidgetStatePropertyAll(t.textStyles.l1),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.colors.action
              : t.colors.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.colors.onAction
              : t.colors.foreground,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: t.colors.border, width: t.stroke.strokeS),
        ),
      ),
    );

InputDecorationTheme _inputTheme(AppTheme t) {
  OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(t.radius.rM),
    borderSide: BorderSide(color: color, width: width),
  );
  final muted = t.colors.foregroundMuted;
  return InputDecorationTheme(
    filled: true,
    fillColor: t.colors.surface,
    contentPadding: EdgeInsets.all(t.spacing.spacingM),
    hintStyle: t.textStyles.b1.copyWith(color: muted),
    counterStyle: t.textStyles.b3.copyWith(color: muted),
    prefixIconColor: muted,
    suffixIconColor: muted,
    border: outline(t.colors.border, t.stroke.strokeS),
    enabledBorder: outline(t.colors.border, t.stroke.strokeS),
    focusedBorder: outline(t.colors.foreground, _outlineWidth),
    errorBorder: outline(t.colors.error, t.stroke.strokeS),
    focusedErrorBorder: outline(t.colors.error, _outlineWidth),
    disabledBorder: outline(
      t.colors.border.withValues(alpha: t.opacity.disabledContent),
      t.stroke.strokeS,
    ),
  );
}

ColorScheme _colorScheme(Brightness brightness, AppColorsTheme c) =>
    ColorScheme(
      brightness: brightness,
      primary: c.action,
      onPrimary: c.onAction,
      secondary: c.action,
      onSecondary: c.onAction,
      tertiary: c.accent,
      onTertiary: c.onAccent,
      error: c.error,
      onError: c.onAction,
      surface: c.background,
      onSurface: c.foreground,
      onSurfaceVariant: c.foregroundMuted,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceMuted,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.border,
      outlineVariant: c.border,
      inverseSurface: c.inverse,
      onInverseSurface: c.onInverse,
    );

TextTheme _textTheme(AppTextStylesTheme s) => TextTheme(
  headlineLarge: s.h1,
  titleLarge: s.h2,
  titleMedium: s.h3,
  bodyLarge: s.b1,
  bodyMedium: s.b2,
  bodySmall: s.b3,
  labelLarge: s.l1,
);
