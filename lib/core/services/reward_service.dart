import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RewardService {
  final _db = FirebaseFirestore.instance;

  Future<void> addRewardPoints(int points) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await _db.collection('users').doc(user.uid).update({
      'points': FieldValue.increment(points),
      'adsWatched': FieldValue.increment(1),
    });
  }

  Future<int> getPoints() async {
    final user = FirebaseAuth.instance.currentUser;

    final doc =
        await _db.collection('users').doc(user!.uid).get();

    return doc['points'] ?? 0;
  }
}