import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../preferences/domain/question_language.dart';
import '../../preferences/presentation/providers/question_language_providers.dart';
import 'learn_style.dart';

/// Changes the language of notes and questions from an app bar.
class LearnLanguageMenu extends ConsumerWidget {
  const LearnLanguageMenu({super.key, required this.selected});

  final QuestionLanguage selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<QuestionLanguage>(
      key: const Key('learn-language-menu'),
      tooltip: context.l10n.questionLanguage,
      initialValue: selected,
      onSelected: (language) => setQuestionLanguage(ref, language),
      itemBuilder: (context) => [
        for (final language in QuestionLanguage.values)
          PopupMenuItem(value: language, child: Text(language.label)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: learnLineColor),
        ),
        child: Text(
          selected.label,
          style: const TextStyle(
            color: learnTextColor,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
