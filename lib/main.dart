import 'package:adimeds_vendor_main/firebase_options.dart';
import 'package:adimeds_vendor_main/push_notifications.dart';
import 'package:adimeds_vendor_main/settings.dart';
import 'package:adimeds_vendor_main/shoplistpage.dart';
import 'package:adimeds_vendor_main/splash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Initialize Notifications (Local Alarm Style)
  await FirebaseApi().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Adhimeds Vendor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/settings': (context) => const SettingsPage(),
        '/shopmanagement': (context) => const ShopListingPage(),
      },
    );
  }
}
