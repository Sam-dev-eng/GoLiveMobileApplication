import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'features/stream/presentation/pages/network_check_page.dart';

class GoLiveHostApp extends StatelessWidget {
  const GoLiveHostApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Keep status/nav bar consistent with dark theme
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF08080D),
      systemNavigationBarIconBrightness: Brightness.light,
    ));

    return MaterialApp(
      title: 'GoLive',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const NetworkCheckPage(),
    );
  }

  ThemeData _buildTheme() {
    const Color accent   = Color(0xFF7C3AED);
    const Color surface  = Color(0xFF111118);
    const Color base     = Color(0xFF08080D);
    const Color elevated = Color(0xFF1A1A24);
    const Color border   = Color(0x18FFFFFF);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary:   accent,
      secondary: const Color(0xFF9333EA),
      surface:   surface,
      onSurface: const Color(0xFFF4F4F5),
      outline:   border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme:  colorScheme,
      scaffoldBackgroundColor: base,
      fontFamily: 'Inter',

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: base,
        foregroundColor: Color(0xFFF4F4F5),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 17,
          color: Color(0xFFF4F4F5),
          letterSpacing: -0.3,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
          statusBarColor: Colors.transparent,
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: Color(0xFF52525B), fontSize: 14),
        labelStyle: const TextStyle(color: Color(0xFFA1A1AA)),
      ),

      // Filled buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          elevation: 0,
        ),
      ),

      // Segmented button
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: accent,
          selectedForegroundColor: Colors.white,
          foregroundColor: const Color(0xFFA1A1AA),
          backgroundColor: elevated,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? Colors.white : const Color(0xFF52525B)),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? accent : const Color(0xFF27272A)),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: elevated,
        side: const BorderSide(color: border),
        labelStyle: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
