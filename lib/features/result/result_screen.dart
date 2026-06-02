import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mcq_app/data/models/result_model.dart';
import 'package:mcq_app/features/screen/review_screen.dart';

import '../home/home_screen.dart';
import '../quiz/quiz_screen.dart';
import '../quiz/review_screen.dart'; // ✅ Review Screen import karein
import '../../core/services/ad_service.dart';
import '../../core/services/leaderboard_service.dart';
import '../../models/result_model.dart'; // ✅ Model import karein

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final String subjectId;
  final String chapterId;
  final String levelId;
  final List<QuestionResult> reviewData; // ✅ Quiz data receive karne ke liye

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.subjectId,
    required this.chapterId,
    required this.levelId,
    required this.reviewData, // ✅ Constructor mein add karein
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final LeaderboardService _service = LeaderboardService();
  bool _saved = false;
  
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _handleResult();
    _loadBannerAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3597317159152104/4952179044',
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _isBannerAdReady = true),
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
        },
      ),
    )..load();
  }

  Future<void> _handleResult() async {
    await _saveUserScore();
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await _service.submitScore(
        user.displayName ?? "Anonymous",
        widget.score,
      );
    }

    AdService.loadInterstitial();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) AdService.showInterstitial();
    });
  }

  Future<void> _saveUserScore() async {
    if (_saved) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'lastScore': widget.score,
      'totalScore': FieldValue.increment(widget.score),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _saved = true;
  }

  @override
  Widget build(BuildContext context) {
    final percent = ((widget.score / widget.total) * 100).toStringAsFixed(1);
    
    final int currentLevelNum = int.tryParse(widget.levelId.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    final String nextLevelId = "level${currentLevelNum + 1}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Result", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), 
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView( // Choti screens par overflow se bachne ke liye
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Score: ${widget.score} / ${widget.total}", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Accuracy: $percent%", style: const TextStyle(fontSize: 20, color: Colors.blueGrey)),
              const SizedBox(height: 40),

              // 1. ✅ REVIEW ANSWERS BUTTON
              SizedBox(
                width: 220,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent, 
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewScreen(results: widget.reviewData),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text("Review Answers", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 15),

              // 2. NEXT LEVEL BUTTON
              SizedBox(
                width: 220,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          subjectId: widget.subjectId,
                          chapterId: widget.chapterId,
                          levelId: nextLevelId,
                        ),
                      ),
                    );
                  },
                  child: const Text("Next Level"),
                ),
              ),
              const SizedBox(height: 10),

              // 3. REPEAT BUTTON
              SizedBox(
                width: 220,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          subjectId: widget.subjectId,
                          chapterId: widget.chapterId,
                          levelId: widget.levelId,
                        ),
                      ),
                    );
                  },
                  child: const Text("Repeat Level"),
                ),
              ),
              const SizedBox(height: 10),

              // 4. HOME BUTTON
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text("Go to Home"),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: _isBannerAdReady && _bannerAd != null
          ? SafeArea(
              child: SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                width: double.infinity,
                child: AdWidget(ad: _bannerAd!),
              ),
            )
          : null,
    );
  }
}