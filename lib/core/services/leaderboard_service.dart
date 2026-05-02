import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardService {
  final _db = FirebaseFirestore.instance;

  Future<void> submitScore(String name, int score) async {
    await _db.collection('leaderboard').add({
      'name': name,
      'score': score,
      'timestamp': DateTime.now(),
    });
  }

  Stream<QuerySnapshot> getLeaderboard() {
    return _db
        .collection('leaderboard')
        .orderBy('score', descending: true)
        .snapshots();
  }
}