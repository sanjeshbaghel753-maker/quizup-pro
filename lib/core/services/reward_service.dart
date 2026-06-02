import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RewardService {
  final _db = FirebaseFirestore.instance;

  Future<void> addRewardPoints(int points) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'points': FieldValue.increment(points),
      'adsWatched': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<int> getPoints() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return 0;

    final doc =
        await _db.collection('users').doc(user.uid).get();

    final data = doc.data();

    if (data == null) return 0;

    return (data['points'] ?? 0) as int;
  }
}