import '../../core/services/firebase_service.dart';
import '../../core/constants/firestore_paths.dart';
import '../models/question_model.dart';

class QuizRepository {
  final FirebaseService _service = FirebaseService();

  Future<List<QuestionModel>> getQuestions(
    String subjectId,
    String chapterId,
    String levelId,
  ) async {
    final snapshot = await _service.getCollectionOnce(
      FirestorePaths.questions(subjectId, chapterId, levelId),
    );

    return snapshot.docs
        .map((doc) =>
            QuestionModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }
}