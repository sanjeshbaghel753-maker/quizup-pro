import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../home/home_screen.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/leaderboard_service.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final LeaderboardService _service = LeaderboardService();

  @override
  void initState() {
    super.initState();

    _saveUserScore();
    _service.submitScore("User", widget.score);

    AdService.loadInterstitial();
    AdService.showInterstitial();
  }

  /// 🔥 Save score to Firebase user profile
  Future<void> _saveUserScore() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'score': FieldValue.increment(widget.score),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Result")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            /// Score display
            Text(
              "Score: ${widget.score} / ${widget.total}",
              style: const TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 20),

            /// Home button
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HomeScreen(),
                  ),
                  (route) => false,
                );
              },
              child: const Text("Go Home"),
            )
          ],
        ),
      ),
    );
  }
}