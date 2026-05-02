import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../levels/level_screen.dart';

class ChapterScreen extends StatelessWidget {
  final String category;

  const ChapterScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection('history')
        .doc(category)
        .collection('chapters');

    return Scaffold(
      appBar: AppBar(
        title: Text(category.toUpperCase()),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: ref.snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No Chapters Found"),
            );
          }

          final chapters = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: chapters.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),

            itemBuilder: (context, index) {
              final doc = chapters[index];
              final chapterId = doc.id;

              final data = doc.data() as Map<String, dynamic>;
              final chapterName = data['name'] ?? chapterId;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LevelScreen(
                        category: category,
                        chapter: chapterId,
                      ),
                    ),
                  );
                },

                child: Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.orange.shade50,
                    ),
                    child: Center(
                      child: Text(
                        chapterName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}