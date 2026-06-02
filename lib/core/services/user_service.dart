import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  Future<void> createUserIfNotExists(User user) async {
    final ref = _db.collection('users').doc(user.uid);

    final doc = await ref.get();

    if (!doc.exists) {
      await ref.set({
        'name': user.displayName ?? 'User',
        'email': user.email ?? '',
        'score': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}