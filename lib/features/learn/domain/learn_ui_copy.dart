import '../../preferences/domain/question_language.dart';

class LearnUiCopy {
  const LearnUiCopy({
    required this.learn,
    required this.lessons,
    required this.examFocus,
    required this.quickRevision,
    required this.practiceThisTopic,
    required this.unavailable,
    required this.comingNext,
    required this.minutes,
    required this.notes,
    required this.practice,
    required this.start,
    required this.resume,
    required this.done,
    required this.comingSoon,
    required this.notesAndPractice,
    required this.generalKnowledge,
    required this.aptitudeAndLanguage,
    required this.answeredOf,
    required this.minuteCount,
  });

  final String learn;
  final String lessons;
  final String examFocus;
  final String quickRevision;
  final String practiceThisTopic;
  final String unavailable;
  final String comingNext;
  final String minutes;
  final String notes;
  final String practice;
  final String start;
  final String resume;
  final String done;
  final String comingSoon;
  final String notesAndPractice;
  final String generalKnowledge;
  final String aptitudeAndLanguage;

  /// "12 of 20" – answered questions out of the set.
  final String Function(int answered, int total) answeredOf;
  final String Function(int minutes) minuteCount;
}

LearnUiCopy learnUiCopy(QuestionLanguage language) => switch (language) {
      QuestionLanguage.english => LearnUiCopy(
          learn: 'Learn',
          lessons: 'Lessons',
          examFocus: 'Exam focus',
          quickRevision: 'Quick revision',
          practiceThisTopic: 'Practice this chapter',
          unavailable: 'This lesson is not available yet.',
          comingNext: 'Coming next',
          minutes: 'min',
          notes: 'Notes',
          practice: 'Practice',
          start: 'Start',
          resume: 'Resume',
          done: 'Done',
          comingSoon: 'Coming soon',
          notesAndPractice: 'Notes, practice',
          generalKnowledge: 'General knowledge',
          aptitudeAndLanguage: 'Aptitude and language',
          answeredOf: (answered, total) => '$answered of $total',
          minuteCount: (minutes) => '$minutes min',
        ),
      QuestionLanguage.hindi => LearnUiCopy(
          learn: 'सीखें',
          lessons: 'पाठ',
          examFocus: 'परीक्षा में क्या महत्वपूर्ण है',
          quickRevision: 'त्वरित पुनरावृत्ति',
          practiceThisTopic: 'इस अध्याय का अभ्यास करें',
          unavailable: 'यह पाठ अभी उपलब्ध नहीं है।',
          comingNext: 'आगे आएगा',
          minutes: 'मिनट',
          notes: 'नोट्स',
          practice: 'अभ्यास',
          start: 'शुरू करें',
          resume: 'जारी रखें',
          done: 'पूरा',
          comingSoon: 'जल्द आ रहा है',
          notesAndPractice: 'नोट्स, अभ्यास',
          generalKnowledge: 'सामान्य ज्ञान',
          aptitudeAndLanguage: 'गणित, तर्क और भाषा',
          answeredOf: (answered, total) => '$total में से $answered',
          minuteCount: (minutes) => '$minutes मिनट',
        ),
      QuestionLanguage.punjabi => LearnUiCopy(
          learn: 'ਸਿੱਖੋ',
          lessons: 'ਪਾਠ',
          examFocus: 'ਪ੍ਰੀਖਿਆ ਲਈ ਮਹੱਤਵਪੂਰਨ',
          quickRevision: 'ਤੁਰੰਤ ਦੁਹਰਾਈ',
          practiceThisTopic: 'ਇਸ ਅਧਿਆਇ ਦਾ ਅਭਿਆਸ ਕਰੋ',
          unavailable: 'ਇਹ ਪਾਠ ਹਾਲੇ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।',
          comingNext: 'ਅੱਗੇ ਆਵੇਗਾ',
          minutes: 'ਮਿੰਟ',
          notes: 'ਨੋਟਸ',
          practice: 'ਅਭਿਆਸ',
          start: 'ਸ਼ੁਰੂ ਕਰੋ',
          resume: 'ਜਾਰੀ ਰੱਖੋ',
          done: 'ਪੂਰਾ',
          comingSoon: 'ਛੇਤੀ ਆ ਰਿਹਾ ਹੈ',
          notesAndPractice: 'ਨੋਟਸ, ਅਭਿਆਸ',
          generalKnowledge: 'ਆਮ ਗਿਆਨ',
          aptitudeAndLanguage: 'ਗਣਿਤ, ਤਰਕ ਅਤੇ ਭਾਸ਼ਾ',
          answeredOf: (answered, total) => '$total ਵਿੱਚੋਂ $answered',
          minuteCount: (minutes) => '$minutes ਮਿੰਟ',
        ),
    };
