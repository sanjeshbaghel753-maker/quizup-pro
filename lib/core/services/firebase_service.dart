import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getCollection(String path) {
    return _db.collection(path).snapshots();
  }

  Future<QuerySnapshot> getCollectionOnce(String path) {
    return _db.collection(path).get();
  }
}