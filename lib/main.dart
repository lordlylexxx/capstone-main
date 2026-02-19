import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
// Use local stub for firebase_dynamic_links so the project builds
// without the actual package installed. Replace with real package
// import when adding `firebase_dynamic_links` to `pubspec.yaml`.
import 'firebase_dynamic_links_stub.dart';

// Import Firebase helper
import 'package:mycapstone_project/firebase_helper.dart';

// Import test helper for debugging
import 'package:mycapstone_project/web/firestore_test.dart';
import 'package:mycapstone_project/web/components/notification_service.dart';

// Import app and web versions
import 'package:mycapstone_project/app/landing.dart' as app;
import 'package:mycapstone_project/web/landing.dart' as web;

// Import AppTheme and ThemeController
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize ThemeController
  Get.put(ThemeController(), permanent: true);
  
  // Initialize NotificationService for web
  if (kIsWeb) {
    Get.put(NotificationService(), permanent: true);
  }

  if (kIsWeb) {
    print('🔵 [FIREBASE] Initializing Firebase for web...');

    // Firebase options for web
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCi_JVTayAfb5cjS1CuYvZeB8Q6HyxBWfY",
        authDomain: "capstone-c98f9.firebaseapp.com",
        projectId: "capstone-c98f9",
        storageBucket: "capstone-c98f9.firebasestorage.app",
        messagingSenderId: "628319595773",
        appId: "1:628319595773:web:afe9520590fad2a3192294",
        measurementId: "G-DFQ4GMPTHP",
      ),
    );
    print('✅ [FIREBASE] Firebase initialized');

    // Configure Firestore settings for web
    // This MUST be done before any Firestore operations
    try {
      print('🔵 [FIRESTORE] Configuring Firestore settings...');

      // Get Firestore instance with the correct database ID
      final firestore = getFirestoreInstance();

      // Important: Check if Firestore is properly initialized
      print('🔵 [FIRESTORE] Firestore instance created: ${firestore.hashCode}');
      print('🔵 [FIRESTORE] App name: ${Firebase.app().name}');
      print('🔵 [FIRESTORE] Project ID: ${Firebase.app().options.projectId}');
      print('🔵 [FIRESTORE] Database ID: capstone-c98f9');

      firestore.settings = const Settings(
        persistenceEnabled: false,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      print('✅ [FIRESTORE] Settings configured successfully');
      print('✅ [FIRESTORE] Ready for operations');

      // Run Firestore connection test
      print('\n🧪 Running Firestore connection test...');
      await testFirestoreConnection();
    } catch (e) {
      print('❌ [FIRESTORE] Configuration error: $e');
      print('⚠️ [FIRESTORE] Continuing anyway...');
    }
  } else {
    // Mobile platforms use google-services.json/GoogleService-Info.plist
    await Firebase.initializeApp();
    // Initialize dynamic links on mobile so password reset and other
    // action links can be handled in-app.
    await _initDynamicLinks();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return GetMaterialApp(
          title: 'Smart Health - Health Monitoring System',
          debugShowCheckedModeBanner: false,
          // Use ThemeController for theme management
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: controller.flutterThemeMode,
          // Platform-specific routing
          home: kIsWeb ? const web.LandingPage() : const app.LandingPage(),
        );
      },
    );
  }
}

Future<void> _initDynamicLinks() async {
  // Only initialize dynamic links on non-web platforms
  if (kIsWeb) return;
  try {
    final dynamicLinks = getFirebaseDynamicLinks();
    final initialLink =
        await dynamicLinks?.getInitialLink();
    if (initialLink?.link != null) {
      // Handle the deep link, e.g., parse parameters and navigate
      // ignore: avoid_print
      print('Dynamic Link (initial): ${initialLink!.link}');
    }

    dynamicLinks?.onLink.listen((dynamicLinkData) {
      final Uri deepLink = dynamicLinkData.link;
      // Handle the deep link - navigate to reset screen or handle code
      // ignore: avoid_print
      print('Dynamic Link (onLink): $deepLink');
    }).onError((error) {
      // ignore: avoid_print
      print('Dynamic Link error: $error');
    });
  } catch (e) {
    // ignore: avoid_print
    print('Error initializing dynamic links: $e');
  }
}

// Platform-aware stub for getFirebaseDynamicLinks
dynamic getFirebaseDynamicLinks() {
  if (kIsWeb) return null;
  // On non-web platforms, FirebaseDynamicLinks is available via conditional import above
  // Use try-catch to avoid undefined name error if not available
  try {
    // ignore: undefined_identifier
    return FirebaseDynamicLinks.instance;
  } catch (_) {
    return null;
  }
}

