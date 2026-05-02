import '../../data/models/question_model.dart';
import '../../data/repositories/quiz_repository.dart';

class QuizController {
  final QuizRepository _repo = QuizRepository();

  List<QuestionModel> questions = [];
  int currentIndex = 0;
  int score = 0;

  Future<void> loadQuestions(String category, String level) async {
    questions = await _repo.getQuestions(category, level);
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

  bool get isFinished => currentIndex >= questions.length - 1;
}