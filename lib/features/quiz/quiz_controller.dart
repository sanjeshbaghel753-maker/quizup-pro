import '../../data/models/question_model.dart';
import '../../data/repositories/quiz_repository.dart';

class QuizController {
  final QuizRepository _repo = QuizRepository();

  List<QuestionModel> questions = [];
  int currentIndex = 0;
  int score = 0;

  Future<void> loadQuestions(
    String subjectId,
    String chapterId,
    String levelId,
  ) async {
    questions = await _repo.getQuestions(
      subjectId,
      chapterId,
      levelId,
    );

    currentIndex = 0;
    score = 0;
  }

  QuestionModel get currentQuestion => questions[currentIndex];

  void checkAnswer(int selectedIndex) {
    if (selectedIndex == currentQuestion.correctAnswer) {
      score++;
    }

    if (currentIndex < questions.length - 1) {
      currentIndex++;
    }
  }

  bool get isFinished => questions.isNotEmpty &&
      currentIndex >= questions.length - 1;
}