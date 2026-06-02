import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/services/progress_service.dart';
import '../../core/constants/firestore_paths.dart';
import '../quiz/quiz_screen.dart';

class LevelScreen extends StatefulWidget {
  final String subjectId;
  final String chapterId;

  const LevelScreen({
    super.key,
    required this.subjectId,
    required this.chapterId,
  });

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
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

  // ✅ Continue Logic: Pehla locked level dhund kar wahan le jayega
  Future<void> _continueQuiz(List<QueryDocumentSnapshot> levels) async {
    String targetLevelId = levels.first.id;

    for (var doc in levels) {
      bool unlocked = await ProgressService.isUnlocked(widget.subjectId, widget.chapterId, doc.id);
      // Level 1 ko ignore karke check karega
      if (!unlocked && doc.id.toLowerCase() != 'level1') {
        targetLevelId = doc.id;
        break;
      }
      targetLevelId = doc.id; 
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          subjectId: widget.subjectId,
          chapterId: widget.chapterId,
          levelId: targetLevelId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String collectionPath = FirestorePaths.levels(widget.subjectId, widget.chapterId);
    final Query ref = FirebaseFirestore.instance.collection(collectionPath);

    return StreamBuilder<QuerySnapshot>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final levels = snapshot.data!.docs;

        return Scaffold(
          // ✅ 1. Title is now "Quizbar"
          appBar: AppBar(
            title: const Text("Quizbar"),
            elevation: 0,
          ),

          body: GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: levels.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final doc = levels[index];
              final levelId = doc.id;
              final data = doc.data() as Map<String, dynamic>;
              final levelName = data['name'] ?? levelId;

              // Check if it's Level 1
              final bool isLevelOne = (levelId.toLowerCase() == 'level1' || index == 0);

              return FutureBuilder<bool>(
                future: isLevelOne 
                    ? Future.value(true) 
                    : ProgressService.isUnlocked(widget.subjectId, widget.chapterId, levelId),
                builder: (context, snap) {
                  // Strict Unlock Logic: Level 1 hamesha open, baaki sirf DB status par
                  final bool unlocked = isLevelOne || (snap.data == true);

                  return ElevatedButton(
                    onPressed: unlocked
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuizScreen(
                                  subjectId: widget.subjectId,
                                  chapterId: widget.chapterId,
                                  levelId: levelId,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: unlocked ? Colors.blue : Colors.grey.shade300,
                      foregroundColor: unlocked ? Colors.white : Colors.black38,
                      elevation: unlocked ? 2 : 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      unlocked ? levelName : "🔒",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              );
            },
          ),

          // ✅ 2. Continue Button at Bottom Right
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _continueQuiz(levels),
            label: const Text("Continue"),
            icon: const Icon(Icons.play_arrow_rounded),
            backgroundColor: Colors.orangeAccent,
          ),

          // ✅ 3. Banner Ad
          bottomNavigationBar: _isBannerAdReady && _bannerAd != null
              ? SizedBox(
                  height: _bannerAd!.size.height.toDouble(),
                  width: _bannerAd!.size.width.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                )
              : null,
        );
      },
    );
  }
}