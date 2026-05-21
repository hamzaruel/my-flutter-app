import 'package:amina_project/firebase_options.dart';
import 'package:amina_project/models/friend_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'views/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  Hive.registerAdapter(FriendModelAdapter());
  await Hive.openBox<FriendModel>('friends');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF7C6FE5);

    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      primary: const Color(0xFF7C6FE5),
      onPrimary: Colors.white,
      surface: const Color(0xFFFBFAFE),
      onSurface: const Color(0xFF1F2030),
      surfaceContainerHighest: const Color(0xFFF1EEFB),
      secondary: const Color(0xFFFFB59B),
      tertiary: const Color(0xFF9BD0C2),
      outline: const Color(0xFFD9D5EA),
    );

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'connectify',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        fontFamily: 'Roboto',
        textTheme: TextTheme(
          displayLarge: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w700),
          titleLarge: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: scheme.onSurface),
          bodyMedium: TextStyle(color: scheme.onSurface.withValues(alpha: 0.75)),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: scheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            textStyle: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 3,
          extendedPadding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          extendedTextStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          extendedIconLabelSpacing: 10,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
