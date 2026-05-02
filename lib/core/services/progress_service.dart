import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressService {

  // 🔥 check unlock
  static Future<bool> isUnlocked(
    String category,
    String chapter,
    String levelId,
  ) async {

    // 🔥 first level always unlocked
    if (levelId == "level1") return true;

    final doc = await FirebaseFirestore.instance
        .collection('history')
        .doc(category)
        .collection('chapters')
        .doc(chapter)
        .collection('levels')
        .doc(levelId)
        .get();

    if (!doc.exists) return false;

    final data = doc.data();
    return data != null && data['unlocked'] == true;
  }

  // 🔥 unlock level
  static Future<void> unlockLevel(
    String category,
    String chapter,
    String levelId,
  ) async {

    await FirebaseFirestore.instance
        .collection('history')
        .doc(category)
        .collection('chapters')
        .doc(chapter)
        .collection('levels')
        .doc(levelId)
        .set({
          'unlocked': true,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }
}