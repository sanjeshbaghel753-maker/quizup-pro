import 'package:flutter/material.dart';
import '../../app/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_){
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // Background color aap apni pasand ka rakh sakte hain
      backgroundColor: Colors.white, 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. App Ka Naam
            Text(
              "QuizUp Pro",
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.blue, // Orange color jo aapne pehle use kiya
              ),
            ),
            SizedBox(height: 10),
            
            // 2. Created By
            Text(
              "Created by Sonu",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 30),

            // 3. Hindi Text (Jai Puth Bali Mata)
            Text(
              "जय पूठ वाली माता",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
                fontFamily: 'Hind', // Agar aapne Hindi font add kiya hai toh
              ),
            ),
            
            SizedBox(height: 50),
            
            // Ek chota sa loader (Optional)
            CircularProgressIndicator(
              color: Colors.orangeAccent,
            ),
          ],
        ),
      ),
    );
  }
}