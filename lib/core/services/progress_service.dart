import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../constants/firestore_paths.dart'; 

class ProgressService {
  
  // 🔥 Check if Level is Unlocked
  static Future<bool> isUnlocked(
    String subjectId,
    String chapterId,
    String levelId,
  ) async {
    // 1. Level 1 hamesha unlocked rahega
    if (levelId.toLowerCase() == 'level1' || levelId == '1') {
      return true; 
    }

    try {
      // 2. Database path generate karna
      final String path = "${FirestorePaths.levels(subjectId, chapterId)}/$levelId";
      final doc = await FirebaseFirestore.instance.doc(path).get();

      if (!doc.exists) return false;

      final data = doc.data();
      if (data == null) return false;

      // 3. Strict Check: Agar field missing hai ya false hai toh locked rahega
      return data['unlocked'] == true;
    } catch (e) {
      debugPrint("Error in ProgressService (isUnlocked): $e");
      return false; // Error aane par safety ke liye level lock rakho
    }
  }

  // 🔥 Unlock Level
  static Future<void> unlockLevel(
    String subjectId,
    String chapterId,
    String levelId,
  ) async {
    try {
      final String path = "${FirestorePaths.levels(subjectId, chapterId)}/$levelId";

      await FirebaseFirestore.instance.doc(path).set({
        'unlocked': true,
        'completed': true,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      debugPrint("Level $levelId unlocked successfully!");
    } catch (e) {
      debugPrint("Error in ProgressService (unlockLevel): $e");
    }
  }
}