import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mcq_app/data/models/result_model.dart';

import '../../core/services/progress_service.dart';
import '../result/result_screen.dart';
import '../../models/result_model.dart';
import 'review_screen.dart';

class QuizScreen extends StatefulWidget {
  final String subjectId;
  final String chapterId;
  final String levelId;

  const QuizScreen({
    super.key,
    required this.subjectId,
    required this.chapterId,
    required this.levelId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  InterstitialAd? _interstitialAd;
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  static int quizCompletionCount = 0; 
  late Future<QuerySnapshot> _questionsFuture;

  Map<int, int?> selectedAnswers = {}; 
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadInterstitialAd();
    _loadBannerAd();
    
    _questionsFuture = FirebaseFirestore.instance
        .collection('history')
        .doc(widget.subjectId)
        .collection('chapters')
        .doc(widget.chapterId)
        .collection('levels')
        .doc(widget.levelId)
        .collection('questions')
        .get();
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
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
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-3597317159152104/3957827424', 
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void showAdThenNavigate(Widget nextScreen) {
    if (_interstitialAd == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextScreen));
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitialAd();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextScreen));
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadInterstitialAd();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextScreen));
      },
    );
    _interstitialAd!.show();
  }

  // ✅ Fixed Submit Quiz Function with Explanation Support
  Future<void> _submitQuiz(List<QueryDocumentSnapshot> questions) async {
    if (isSubmitting) return;
    setState(() => isSubmitting = true);

    int finalScore = 0;
    List<QuestionResult> reviewList = []; 

    for (int i = 0; i < questions.length; i++) {
      final data = questions[i].data() as Map<String, dynamic>;
      final List<String> options = List<String>.from(data['options'] ?? []);
      final dynamic correctAnswerIndex = data['correctAnswer'];
      
      String qText = data['question'] ?? 'No Question';
      
      // Index parsing ko safe banaya
      int correctIdx = int.tryParse(correctAnswerIndex.toString()) ?? 0;
      String correctAnsText = options.isNotEmpty ? options[correctIdx] : "N/A";
      
      String selectedAnsText = selectedAnswers[i] != null 
          ? options[selectedAnswers[i]!] 
          : "Not Answered";

      // ✅ Firebase se 'explanation' field uthana
      String explanationText = data['explanation'] ?? "Is sawal ke liye koi extra detail available nahi hai.";

      // Result save karna with Explanation
      reviewList.add(QuestionResult(
        question: qText,
        correctAnswer: correctAnsText,
        selectedAnswer: selectedAnsText,
        explanation: explanationText, // ✅ Ab model mein ye save ho jayega
      ));

      if (selectedAnswers[i] != null && selectedAnswers[i].toString() == correctAnswerIndex.toString()) {
        finalScore++;
      }
    }

    quizCompletionCount++;
    int levelNum = int.tryParse(widget.levelId.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final nextLevelId = "level${levelNum + 1}";

    await ProgressService.unlockLevel(widget.subjectId, widget.chapterId, nextLevelId);

    if (!mounted) return;

    // ResultScreen par reviewList pass kar rahe hain
    final resultScreen = ResultScreen(
      score: finalScore,
      total: questions.length,
      subjectId: widget.subjectId,
      chapterId: widget.chapterId,
      levelId: widget.levelId,
      reviewData: reviewList, 
    );

    if (quizCompletionCount % 3 == 0) {
      showAdThenNavigate(resultScreen);
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => resultScreen));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: _questionsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Scaffold(body: Center(child: Text("Error loading questions")));
        if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Scaffold(body: Center(child: Text("No Questions Found")));

        final questions = snapshot.data!.docs;
        final data = questions[currentIndex].data() as Map<String, dynamic>;
        final List<String> options = List<String>.from(data['options'] ?? []);
        
        bool isLastQuestion = currentIndex == questions.length - 1;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false, 
            leadingWidth: 100, 
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Exit", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            title: Text(
              "${currentIndex + 1} / ${questions.length}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            actions: isLastQuestion
            ? []
            :[
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    width: 90,
                    child: ElevatedButton(
                      onPressed: () => _submitQuiz(questions),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Submit", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
          ),
          body: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        data['question'] ?? 'No Question',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: ListView.builder(
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            bool isSelected = selectedAnswers[currentIndex] == index;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.all(15),
                                  backgroundColor: isSelected ? Colors.blue : Colors.white,
                                  foregroundColor: isSelected ? Colors.white : Colors.black87,
                                  elevation: isSelected ? 4 : 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: isSelected ? Colors.blue : Colors.grey.shade300),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (selectedAnswers[currentIndex] == index) {
                                      selectedAnswers[currentIndex] = null; 
                                    } else {
                                      selectedAnswers[currentIndex] = index; 
                                    }
                                  });
                                },
                                child: Text(options[index], style: const TextStyle(fontSize: 17)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: currentIndex > 0 ? () => setState(() => currentIndex--) : null,
                      icon: const Icon(Icons.arrow_back_ios, size: 14),
                      label: const Text("Previous"),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (isLastQuestion) {
                          _submitQuiz(questions);
                        } else {
                          setState(() => currentIndex++);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLastQuestion ? Colors.green : Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                        elevation: 3,
                      ),
                      child: Row(
                        children: [
                          Text(isLastQuestion ? "Submit" : "Next"),
                          if (!isLastQuestion) const SizedBox(width: 8),
                          if (!isLastQuestion) const Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
            ],
          ),
          bottomNavigationBar: _isBannerAdReady && _bannerAd != null
              ? SafeArea(
                  child: SizedBox(
                    height: _bannerAd!.size.height.toDouble(),
                    width: double.infinity,
                    child: AdWidget(ad: _bannerAd!),
                  ),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}