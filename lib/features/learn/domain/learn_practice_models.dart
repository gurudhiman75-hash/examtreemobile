class LearnPracticeTopic {
  const LearnPracticeTopic({
    required this.id,
    required this.submoduleId,
    required this.title,
    required this.subtitle,
    required this.questionTarget,
    required this.practiceTags,
    this.available = true,
  });

  final String id;
  final String submoduleId;
  final String title;
  final String subtitle;
  final int questionTarget;
  final List<String> practiceTags;
  final bool available;
}

enum LearnPracticeStatus { notStarted, inProgress, completed }

class LearnPracticeProgress {
  const LearnPracticeProgress({
    required this.topicId,
    required this.status,
    required this.currentQuestion,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.updatedAt,
  });

  final String topicId;
  final LearnPracticeStatus status;
  final int currentQuestion;
  final int totalQuestions;
  final int correctAnswers;
  final DateTime updatedAt;

  double get accuracy =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;
}
