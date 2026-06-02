import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ Added

import '../levels/level_screen.dart';

class ChapterScreen extends StatefulWidget {
  final String subjectId;

  const ChapterScreen({
    super.key,
    required this.subjectId,
  });

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;
  String? lastChapterId; // ✅ Last visited store karne ke liye

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadLastVisited(); // ✅ Purana data load karo
  }

  // ✅ 1. Last visited chapter ID fetch karna
  Future<void> _loadLastVisited() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lastChapterId = prefs.getString('last_ch_${widget.subjectId}');
    });
  }

  // ✅ 2. Continue Logic (LevelScreen jaisa interface)
  void _continueChapter(List<QueryDocumentSnapshot> chapters) {
    // Agar pehle kabhi koi click kiya hai toh wahi open karo, nahi toh pehla wala
    String targetId = lastChapterId ?? chapters.first.id;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LevelScreen(
          subjectId: widget.subjectId,
          chapterId: targetId,
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection('history')
        .doc(widget.subjectId)
        .collection('chapters');

    return StreamBuilder<QuerySnapshot>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final chapters = snapshot.data!.docs;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.subjectId.toUpperCase()),
            centerTitle: true,
          ),
          
          body: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: chapters.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final doc = chapters[index];
              final data = doc.data() as Map<String, dynamic>;
              final name = data['name'] ?? doc.id;

              return GestureDetector(
                onTap: () async {
                  // ✅ Save current chapter as last visited
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('last_ch_${widget.subjectId}', doc.id);
                  
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LevelScreen(
                        subjectId: widget.subjectId,
                        chapterId: doc.id,
                      ),
                    ),
                  ).then((_) => _loadLastVisited()); // Wapas aane par update
                },
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.orange.shade50,
                    ),
                    child: Center(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // ✅ SAME BUTTON AS LEVEL SCREEN
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _continueChapter(chapters),
            label: const Text("Continue"),
            icon: const Icon(Icons.play_arrow_rounded),
            backgroundColor: Colors.orangeAccent,
          ),

          bottomNavigationBar: _isBannerAdReady && _bannerAd != null
              ? SafeArea(
                  child: SizedBox(
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  ),
                )
              : null,
        );
      },
    );
  }
}