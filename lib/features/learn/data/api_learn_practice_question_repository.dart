import 'package:dio/dio.dart';

import '../domain/learn_practice_models.dart';
import '../domain/learn_practice_question.dart';

class ApiLearnPracticeQuestionRepository
    implements LearnPracticeQuestionRepository {
  ApiLearnPracticeQuestionRepository(this._dio);

  final Dio _dio;

  /// Sections released by the server. Servers without this endpoint, and any
  /// network failure, mean that no extra section is shown.
  Future<List<LearnRemoteSection>> loadReleasedSections() async {
    try {
      final response = await _dio.get<Object?>('/learn/practice/sections');
      return parseReleasedSections(response.data);
    } on DioException {
      return const <LearnRemoteSection>[];
    }
  }

  static List<LearnRemoteSection> parseReleasedSections(Object? data) {
    final raw = data is Map ? data['sections'] : null;
    if (raw is! List) return const <LearnRemoteSection>[];
    return [
      for (final section in raw.whereType<Map>())
        LearnRemoteSection(
          id: section['id']?.toString() ?? '',
          questionCounts: {
            if (section['topics'] case final List topics)
              for (final topic in topics.whereType<Map>())
                topic['id']?.toString() ?? '':
                    (topic['questionCount'] as num?)?.toInt() ?? 0,
          },
        ),
    ];
  }

  @override
  Future<List<LearnPracticeQuestion>> loadQuestions({
    required String topicId,
    required int limit,
    required String language,
    String tagQuery = '',
    bool fresh = false,
  }) async {
    final response = await _dio.get<Object?>(
      '/learn/practice/questions',
      queryParameters: {
        'topicId': topicId,
        'limit': limit,
        'language': language,
        if (tagQuery.trim().isNotEmpty) 'tags': tagQuery.trim(),
        if (fresh) 'fresh': '1',
      },
    );
    final data = response.data;
    final raw = data is Map
        ? data['questions']
        : data;
    if (raw is! List) return const <LearnPracticeQuestion>[];
    return raw
        .whereType<Map>()
        .map(
          (item) => LearnPracticeQuestion.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where(
          (question) =>
              question.id.isNotEmpty &&
              question.text.isNotEmpty &&
              question.options.length >= 2,
        )
        .toList(growable: false);
  }
}
