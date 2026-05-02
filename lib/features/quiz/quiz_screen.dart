import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

import '../../core/services/progress_service.dart';
import '../result/result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String category;
  final String chapter;
  final String level;

  const QuizScreen({
    super.key,
    required this.category,
    required this.chapter,
    required this.level,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int score = 0;

  InterstitialAd? _interstitialAd;
  int quizCount = 0;

  late Future<QuerySnapshot> _questionsFuture;

  @override
  void initState() {
    super.initState();

    loadAd();

    // ⚡ Load once (NO STREAM → NO LAG)
    _questionsFuture = FirebaseFirestore.instance
        .collection('history')
        .doc(widget.category)
        .collection('chapters')
        .doc(widget.chapter)
        .collection('levels')
        .doc(widget.level)
        .collection('questions')
        .get();
  }

  void loadAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/1033173712',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  void showAdThenNavigate(Widget nextScreen) {
    if (_interstitialAd == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => nextScreen),
        );
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadAd();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => nextScreen),
        );
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quiz ${widget.level}"),
      ),

      body: FutureBuilder<QuerySnapshot>(
        future: _questionsFuture,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Questions Found"));
          }

          final questions = snapshot.data!.docs;

          if (currentIndex >= questions.length) {
            return const Center(child: Text("Quiz Finished"));
          }

          final data =
              questions[currentIndex].data() as Map<String, dynamic>;

          if (kDebugMode) {
            debugPrint("QUESTION DATA: $data");
          }

          final List<String> options =
              List<String>.from(data['options'] ?? []);

          final int correctIndex = data['correctIndex'] ?? 0;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Text(
                  data['question'] ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),

                const SizedBox(height: 20),

                ...List.generate(options.length, (index) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ElevatedButton(
                      onPressed: () async {

                        if (index == correctIndex) {
                          score++;
                        }

                        if (currentIndex < questions.length - 1) {
                          setState(() => currentIndex++);
                        } else {

                          quizCount++;

                          final levelNum =
                              int.parse(widget.level.replaceAll('level', ''));

                          final nextLevel = "level${levelNum + 1}";

                          await ProgressService.unlockLevel(
                            widget.category,
                            widget.chapter,
                            nextLevel,
                          );

                          final resultScreen = ResultScreen(
                            score: score,
                            total: questions.length,
                          );

                          if (quizCount % 3 == 0) {
                            showAdThenNavigate(resultScreen);
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => resultScreen,
                              ),
                            );
                          }
                        }
                      },
                      child: Text(options[index]),
                    ),
                  );
                }),

                const SizedBox(height: 20),

                Text(
                  "Question ${currentIndex + 1}/${questions.length}",
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}