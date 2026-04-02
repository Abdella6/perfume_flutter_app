import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..loadData(),
      child: const PerfumeApp(),
    ),
  );
}

class PerfumeApp extends StatelessWidget {
  const PerfumeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<AppProvider>().isArabic;

    return MaterialApp(
      title: 'Fragrance Studio',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      locale: isAr ? const Locale('ar') : const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeScreen(),
      routes: {
        '/admin-login': (_) => const AdminLoginScreen(),
        '/admin-dashboard': (_) => const AdminDashboardScreen(),
      },
      builder: (context, child) {
        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBackground,
      colorScheme: const ColorScheme.dark(
        primary: kGold,
        secondary: kGoldLight,
        surface: kSurface,
        error: kError,
        onPrimary: kBackground,
        onSecondary: kBackground,
        onSurface: kText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: kBackground,
        foregroundColor: kText,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: kText,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
        iconTheme: IconThemeData(color: kText),
      ),
      textTheme: const TextTheme(
        displayLarge:   TextStyle(color: kText, fontWeight: FontWeight.bold),
        displayMedium:  TextStyle(color: kText, fontWeight: FontWeight.bold),
        headlineLarge:  TextStyle(color: kText, fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(color: kText, fontWeight: FontWeight.w600),
        headlineSmall:  TextStyle(color: kText, fontWeight: FontWeight.w600),
        titleLarge:     TextStyle(color: kText, fontWeight: FontWeight.w600),
        titleMedium:    TextStyle(color: kText),
        titleSmall:     TextStyle(color: kTextSecondary),
        bodyLarge:      TextStyle(color: kText),
        bodyMedium:     TextStyle(color: kTextSecondary),
        bodySmall:      TextStyle(color: kTextHint),
        labelLarge:     TextStyle(color: kGold, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kSurface2,
        labelStyle: const TextStyle(color: kTextSecondary),
        hintStyle: const TextStyle(color: kTextHint),
        prefixIconColor: kGold,
        suffixIconColor: kTextSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: const BorderSide(color: kDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: const BorderSide(color: kDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: const BorderSide(color: kGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: const BorderSide(color: kError),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: const BorderSide(color: kError, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kGold,
          foregroundColor: kBackground,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
          elevation: 0,
        ),
      ),
      cardTheme: const CardTheme(
        color: kSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(kRadiusL)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: kSurface2,
        selectedColor: kGold,
        labelStyle: const TextStyle(color: kText, fontSize: 13),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      dividerTheme: const DividerThemeData(
        color: kDivider,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: kSurface3,
        contentTextStyle: const TextStyle(color: kText),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
