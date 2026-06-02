import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart'; 

import 'firebase_options.dart';
import 'app/app.dart';
import 'features/auth/login_screen.dart';

void main() async {
  // 1. Flutter binding ensure karna zaroori hai
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Firebase initialize karna (options ke saath)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. AdMob SDK initialize karna (VERY IMPORTANT)
  // Iske bina ads load nahi honge
  await MobileAds.instance.initialize();

  runApp(const MyAppWrapper());
}

class MyAppWrapper extends StatelessWidget {
  const MyAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // 🔄 Jab tak login status check ho raha hai
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        // ✅ Agar user logged in hai, toh main app par le jao
        if (snapshot.hasData) {
          return const MyApp();
        }

        // ❌ Agar logged in nahi hai, toh login screen dikhao
        return const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: LoginScreen(),
        );
      },
    );
  }
}