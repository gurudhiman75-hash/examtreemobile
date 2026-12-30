import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/learn_practice_models.dart';
import 'providers/learn_practice_providers.dart';

/// Learn shares the warm page, navy and amber palette of the approved Home.
const learnPageColor = Color(0xFFFAF7F1);
const learnInkColor = Color(0xFF162B47);
const learnTextColor = Color(0xFF10264A);
const learnMutedColor = Color(0xFF5A677A);
const learnLineColor = Color(0xFFE9E3D3);
const learnAmberColor = Color(0xFFFFD482);
const learnTrackColor = Color(0xFFEFE9DA);
const learnDoneColor = Color(0xFF1B6B4A);

/// Opens a practice set. A finished set is cleared first, so the student gets
/// new questions instead of the last screen of the old set.
Future<void> openLearnPractice(
  BuildContext context,
  WidgetRef ref,
  String topicId,
) async {
  final store = ref.read(learnPracticeProgressStoreProvider);
  LearnPracticeProgress? saved;
  try {
    saved = await store.read(topicId);
    if (saved?.status == LearnPracticeStatus.completed) {
      await store.clear(topicId);
      ref
        ..invalidate(learnPracticeProgressProvider(topicId))
        ..invalidate(learnPracticeProgressListProvider)
        ..invalidate(learnPracticeQuestionsProvider);
    }
  } catch (_) {
    // Saved progress is a convenience; practice must still open without it.
  }
  if (!context.mounted) return;
  final fresh = saved?.status == LearnPracticeStatus.completed
      ? '&fresh=1'
      : '';
  await context.push<void>(
    '/learn-practice?topic=${Uri.encodeQueryComponent(topicId)}$fresh',
  );
}
