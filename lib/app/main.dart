import 'package:mycapstone_project/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app/landing.dart';

// Custom Color Palette

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    // Firebase options for web
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCi_JVTayAfb5cjS1CuYvZeB8Q6HyxBWfY",
        authDomain: "capstone-c98f9.firebaseapp.com",
        projectId: "capstone-c98f9",
        storageBucket: "capstone-c98f9.firebasestorage.app",
        messagingSenderId: "628319595773",
        appId: "1:628319595773:web:afe9520590fad2a3192294",
        measurementId: "G-DFQ4GMPTHP"
      ),
    );
  } else {
    // Mobile platforms use google-services.json/GoogleService-Info.plist
    await Firebase.initializeApp();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Health Monitoring System',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.light(
          primary: AppTheme.primaryAqua,
          onPrimary: AppTheme.darkDeepTeal,
          secondary: AppTheme.secondaryIceBlue,
          onSecondary: AppTheme.darkDeepTeal,
          surface: AppTheme.lightOffWhite,
          onSurface: AppTheme.darkDeepTeal,
          outline: AppTheme.mutedCoolGray,
          outlineVariant: AppTheme.mutedCoolGray,
          error: const Color(0xFFD32F2F),
          onError: Colors.white,
        ),
        scaffoldBackgroundColor: AppTheme.lightOffWhite,
        appBarTheme: AppBarTheme(
          backgroundColor: AppTheme.darkDeepTeal,
          foregroundColor: AppTheme.lightOffWhite,
          elevation: 0,
          centerTitle: false,
          iconTheme: const IconThemeData(color: AppTheme.lightOffWhite),
          titleTextStyle: const TextStyle(
            color: AppTheme.lightOffWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryAqua,
            foregroundColor: AppTheme.darkDeepTeal,
            elevation: 2,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryAqua,
            side: const BorderSide(color: AppTheme.primaryAqua, width: 2),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryAqua,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          fillColor: Colors.white,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.mutedCoolGray),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.mutedCoolGray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.primaryAqua, width: 2),
          ),
          labelStyle: const TextStyle(color: AppTheme.darkDeepTeal),
          hintStyle: const TextStyle(color: AppTheme.mutedCoolGray),
          prefixIconColor: AppTheme.mutedCoolGray,
          suffixIconColor: AppTheme.mutedCoolGray,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          displayMedium: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          displaySmall: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          headlineSmall: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            color: AppTheme.darkDeepTeal,
            fontSize: 14,
          ),
          bodySmall: TextStyle(
            color: AppTheme.mutedCoolGray,
            fontSize: 12,
          ),
          labelSmall: TextStyle(
            color: AppTheme.mutedCoolGray,
            fontSize: 11,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: AppTheme.darkDeepTeal,
          selectedItemColor: AppTheme.primaryAqua,
          unselectedItemColor: AppTheme.secondaryIceBlue,
          elevation: 8,
          type: BottomNavigationBarType.fixed,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppTheme.primaryAqua,
          foregroundColor: AppTheme.darkDeepTeal,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        dividerColor: AppTheme.mutedCoolGray,
        iconTheme: const IconThemeData(color: AppTheme.darkDeepTeal),
      ),
      home: const LandingPage(),
    );
  }
}
