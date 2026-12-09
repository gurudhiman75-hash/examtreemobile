import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../learn/domain/learning_resource.dart';
import '../../../preferences/presentation/providers/question_language_providers.dart';
import '../../../learn/presentation/providers/learning_resources_providers.dart';
import '../../domain/current_affairs_day.dart';

/// The language the reader picked for stories on this screen. Null means
/// "follow the question language", which is the default.
class CurrentAffairsLanguage extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String code) => state = code;
}

final currentAffairsLanguageProvider =
    NotifierProvider<CurrentAffairsLanguage, String?>(
      CurrentAffairsLanguage.new,
    );

/// The language code in use: the reader's pick, else their question language.
final currentAffairsLanguageCodeProvider = Provider<String>((ref) {
  final picked = ref.watch(currentAffairsLanguageProvider);
  if (picked != null) return picked;
  final question = ref.watch(questionLanguageProvider).value;
  return question == null ? 'en' : learningResourceLanguageCode(question);
});

enum CurrentAffairsTextSize {
  standard(1),
  large(1.2),
  extraLarge(1.4);

  const CurrentAffairsTextSize(this.factor);

  final double factor;
}

/// A reading preference shared across days, languages and visits in this session.
class CurrentAffairsReadingSize extends Notifier<CurrentAffairsTextSize> {
  @override
  CurrentAffairsTextSize build() => CurrentAffairsTextSize.standard;

  void select(CurrentAffairsTextSize size) => state = size;
}

final currentAffairsReadingSizeProvider =
    NotifierProvider<CurrentAffairsReadingSize, CurrentAffairsTextSize>(
      CurrentAffairsReadingSize.new,
    );

class CurrentAffairsDay {
  const CurrentAffairsDay({this.article, this.quiz});

  final LearningResourceSummary? article;
  final LearningResourceSummary? quiz;
}

class CurrentAffairsFeed {
  const CurrentAffairsFeed({required this.days, required this.earlier});

  /// Newest first: `yyyy-MM-dd` and what is published for that day.
  final List<MapEntry<String, CurrentAffairsDay>> days;

  /// Current-affairs resources that are not a Quick Desk day (PDFs and older
  /// briefings).
  final List<LearningResourceSummary> earlier;
}

CurrentAffairsFeed buildCurrentAffairsFeed(
  Iterable<LearningResourceSummary> resources,
) {
  final byDay = <String, CurrentAffairsDay>{};
  final earlier = <LearningResourceSummary>[];
  for (final item in resources) {
    if (item.category != LearningResourceCategory.currentAffairs) continue;
    final parsed = quickDay(item.publicCode);
    if (parsed == null) {
      earlier.add(item);
      continue;
    }
    final existing = byDay[parsed.date];
    byDay[parsed.date] = parsed.quiz
        ? CurrentAffairsDay(article: existing?.article, quiz: item)
        : CurrentAffairsDay(article: item, quiz: existing?.quiz);
  }
  final days = byDay.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
  return CurrentAffairsFeed(days: days, earlier: earlier);
}

final currentAffairsFeedProvider =
    FutureProvider.family<CurrentAffairsFeed, String>((ref, language) async {
      final repository = ref.watch(learningResourcesRepositoryProvider);
      final resources = await repository.loadResources(
        languageCode: language,
        category: LearningResourceCategory.currentAffairs,
      );
      return buildCurrentAffairsFeed(resources);
    });

final currentAffairsStoriesProvider =
    FutureProvider.family<List<DayStory>, String>((ref, resourceId) async {
      final detail = await ref.watch(
        learningResourceDetailProvider(resourceId).future,
      );
      return parseDay(detail.bodyMarkdown);
    });

final currentAffairsQuizProvider =
    FutureProvider.family<List<QuizQuestion>, String>((ref, resourceId) async {
      final detail = await ref.watch(
        learningResourceDetailProvider(resourceId).future,
      );
      return parseQuiz(detail.bodyMarkdown);
    });
