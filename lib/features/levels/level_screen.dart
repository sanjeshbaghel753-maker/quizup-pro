import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/services/progress_service.dart';
import '../quiz/quiz_screen.dart';

class LevelScreen extends StatelessWidget {
  final String category;
  final String chapter;

  const LevelScreen({
    super.key,
    required this.category,
    required this.chapter,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection('history')
        .doc(category)
        .collection('chapters')
        .doc(chapter)
        .collection('levels');

    return Scaffold(
      appBar: AppBar(
        title: Text("$category → $chapter"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: ref.snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Levels Found"));
          }

          final levels = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: levels.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),

            itemBuilder: (context, index) {
              final doc = levels[index];
              final levelId = doc.id;

              final data = doc.data() as Map<String, dynamic>;
              final levelName = data['name'] ?? levelId;

              return FutureBuilder<bool>(
                future: ProgressService.isUnlocked(
                  category,
                  chapter,
                  levelId,
                ),

                builder: (context, snap) {
                  final unlocked = snap.data ?? false;

                  return ElevatedButton(
                    onPressed: unlocked
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuizScreen(
                                  category: category,
                                  chapter: chapter,
                                  level: levelId,
                                ),
                              ),
                            );
                          }
                        : null,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: unlocked
                          ? Colors.blue
                          : Colors.grey,
                    ),

                    child: Text(
                      unlocked ? levelName : "🔒",
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}