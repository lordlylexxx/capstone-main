import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/web/wrapper.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';
import 'package:mycapstone_project/web/components/notification_service.dart';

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
  
  // Initialize ThemeController
  Get.put(ThemeController(), permanent: true);
  
  // Initialize NotificationService
  Get.put(NotificationService(), permanent: true);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use GetBuilder to rebuild when theme changes
    return GetBuilder<ThemeController>(
      builder: (controller) {
        // Use GetMaterialApp for GetX transitions
        return GetMaterialApp(
          title: 'Smart Health - Health Monitoring System',
          debugShowCheckedModeBanner: false,
          
          // Theme configuration
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          // Use controller's theme mode
          themeMode: controller.flutterThemeMode,
          
          // Industry-standard page transitions - smooth fade + slide
          defaultTransition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 300),
          
          // Custom page route settings for web
          builder: (context, child) {
            return ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
              ),
              child: child ?? const SizedBox(),
            );
          },
          
          home: const Wrapper(),
        );
      },
    );
  }
}

