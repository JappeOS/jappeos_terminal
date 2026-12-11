//  jappeos_terminal, A terminal emulator for JappeOS, built with Flutter.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'dart:async';

import 'package:jappeos_services/jappeos_services.dart' as svc;
import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'main_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  static const int _kInitThemeTimeoutMs = 100;
  final kThemeLight = _getTheme(false);
  final kThemeDark = _getTheme(true);
  late final Timer _initTimer;
  bool _initTimerRanOut = false;

  @override
  void initState() {
    super.initState();
    _initTimer = Timer(
      const Duration(milliseconds: _kInitThemeTimeoutMs),
      () => setState(() => _initTimerRanOut = true),
    );
  }

  @override
  void dispose() {
    _initTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const title = 'Terminal';
    return svc.JappeosServiceProvider(
      child: Builder(
        builder: (context) {
          final scheme = context.select<svc.DesktopSettingsService, svc.ColorScheme?>(
            (v) => v.appearanceColorScheme,
          );

          ThemeMode mode;
          if (scheme == svc.ColorScheme.light) {
            mode = ThemeMode.light;
            _initTimer.cancel();
          } else if (scheme == svc.ColorScheme.dark) {
            mode = ThemeMode.dark;
            _initTimer.cancel();
          } else {
            mode = ThemeMode.system;
          }

          return !_initTimer.isActive || _initTimerRanOut ? ShadcnApp(
            title: title,
            theme: kThemeLight,
            darkTheme: kThemeDark,
            themeMode: mode,
            debugShowCheckedModeBanner: false,
            home: MainPage(title: title),
          ) : SizedBox.shrink();
        }
      ),
    );
  }

  static ThemeData _getTheme(bool dark) {
    final subsurfaceOpacity = 0.125;
    return ThemeData(
      colorScheme: dark
          ? _getDarkDefaultColor(subsurfaceOpacity)
          : _getLightDefaultColor(subsurfaceOpacity),
      radius: 0.9,
      surfaceOpacity: 0.6,
      surfaceBlur: 30,
    );
  }

  /// Light defaultcolor color scheme.
  static ColorScheme _getLightDefaultColor(double surfaceOpacity) {
    final bgColor = Color(0xFFFFFFFF);
    final extraTranspConstrast = 0.075;
    return ColorScheme(
      brightness: Brightness.light,
      background: bgColor,
      foreground: Color(0xFF0A0A0A),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF0A0A0A),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF0A0A0A),
      primary: Color(0xFF171717),
      primaryForeground: Color(0xFFFAFAFA),
      secondary: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFFF5F5F5).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      secondaryForeground: Color(0xFF171717),
      muted: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFFF5F5F5).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      mutedForeground: Color(0xFF737373),
      accent: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFFF5F5F5).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      accentForeground: Color(0xFF171717),
      destructive: Color(0xFFE7000B),
      border: Color(0xFFE5E5E5),
      input: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFFE5E5E5).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      ring: Color(0xFFA1A1A1),
      chart1: Color(0xFFF54900),
      chart2: Color(0xFF009689),
      chart3: Color(0xFF104E64),
      chart4: Color(0xFFFFB900),
      chart5: Color(0xFFFE9A00),
      sidebar: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFFFAFAFA).getContrastColor(0),
        surfaceOpacity: surfaceOpacity,
      ),
      sidebarForeground: Color(0xFF0A0A0A),
      sidebarPrimary: Color(0xFF171717),
      sidebarPrimaryForeground: Color(0xFFFAFAFA),
      sidebarAccent: Color(0xFFF5F5F5),
      sidebarAccentForeground: Color(0xFF171717),
      sidebarBorder: Color(0xFFE5E5E5),
      sidebarRing: Color(0xFFA1A1A1),
    );
  }

  /// Dark defaultcolor color scheme.
  static ColorScheme _getDarkDefaultColor(double surfaceOpacity) {
    final bgColor = Color(0xFF0A0A0A);
    final extraTranspConstrast = 0.0;
    return ColorScheme(
      brightness: Brightness.dark,
      background: bgColor,
      foreground: Color(0xFFFAFAFA),
      card: Color(0xFF171717),
      cardForeground: Color(0xFFFAFAFA),
      popover: Color(0xFF171717),
      popoverForeground: Color(0xFFFAFAFA),
      primary: Color(0xFFE5E5E5),
      primaryForeground: Color(0xFF171717),
      secondary: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFF262626).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      secondaryForeground: Color(0xFFFAFAFA),
      muted: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFF262626).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      mutedForeground: Color(0xFFA1A1A1),
      accent: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFF262626).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      accentForeground: Color(0xFFFAFAFA),
      destructive: Color(0xFFFF6467),
      border: Color(0x1AFFFFFF),
      input: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0x26FFFFFF).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      ring: Color(0xFF737373),
      chart1: Color(0xFF1447E6),
      chart2: Color(0xFF00BC7D),
      chart3: Color(0xFFFE9A00),
      chart4: Color(0xFFAD46FF),
      chart5: Color(0xFFFF2056),
      sidebar: _calculateTransparentColorClamped(
        bgColor: bgColor,
        bgSecondaryColor: Color(0xFF171717).getContrastColor(extraTranspConstrast),
        surfaceOpacity: surfaceOpacity,
      ),
      sidebarForeground: Color(0xFFFAFAFA),
      sidebarPrimary: Color(0xFF1447E6),
      sidebarPrimaryForeground: Color(0xFFFAFAFA),
      sidebarAccent: Color(0xFF262626),
      sidebarAccentForeground: Color(0xFFFAFAFA),
      sidebarBorder: Color(0x1AFFFFFF),
      sidebarRing: Color(0xFF737373),
    );
  }

  static Color _calculateTransparentColorClamped({
    required Color bgColor,
    required Color bgSecondaryColor,
    required double surfaceOpacity,
  }) {
    if (surfaceOpacity < 0.0 || surfaceOpacity > 1.0) {
      throw ArgumentError.value(
        surfaceOpacity,
        'surfaceOpacity',
        'Must be between 0.0 and 1.0.',
      );
    }

    // Flutter's Color.fromARGB uses an 8-bit alpha channel.
    final alphaByte = (surfaceOpacity * 255).round();
    final alpha = alphaByte / 255.0;

    // At zero opacity, the overlay cannot change the background.
    if (alphaByte == 0) {
      if (bgSecondaryColor == bgColor) {
        return Color.fromARGB(
          0,
          (bgColor.r * 255.0).round() & 0xff,
          (bgColor.g * 255.0).round() & 0xff,
          (bgColor.b * 255.0).round() & 0xff,
        );
      }

      return Colors.transparent;
    }

    int adjustChannel(int background, int target) {
      // C_overlay = C_background + (C_target - C_background) / alpha
      final adjusted = background + (target - background) / alpha;
      return adjusted.clamp(0, 255).round();
    }

    final red = adjustChannel((bgColor.r * 255.0).round() & 0xff, (bgSecondaryColor.r * 255.0).round() & 0xff);
    final green = adjustChannel((bgColor.g * 255.0).round() & 0xff, (bgSecondaryColor.g * 255.0).round() & 0xff);
    final blue = adjustChannel((bgColor.b * 255.0).round() & 0xff, (bgSecondaryColor.b * 255.0).round() & 0xff);
    return Color.fromARGB(alphaByte, red, green, blue);
  }
}