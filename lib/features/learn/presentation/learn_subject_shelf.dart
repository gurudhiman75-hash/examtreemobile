import '../../../shared/widgets/study_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../preferences/domain/question_language.dart';
import '../../preferences/presentation/providers/question_language_providers.dart';
import '../data/learn_practice_catalog.dart';
import '../data/learn_subject_catalog.dart';
import '../data/polity_learn_localizations.dart';
import '../domain/learn_practice_models.dart';
import '../domain/learn_ui_copy.dart';
import 'learn_style.dart';
import 'providers/learn_practice_providers.dart';

export 'learn_style.dart' show learnPageColor;

/// The practice set the student left unfinished most recently. Hidden when
/// there is nothing to resume.
class LearnResumeCard extends ConsumerWidget {
  const LearnResumeCard({super.key, this.fallback = const SizedBox.shrink(), this.compact = false});
  final Widget fallback;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language =
        ref.watch(questionLanguageProvider).value ?? QuestionLanguage.english;
    final progress =
        ref.watch(learnPracticeProgressListProvider).value ??
        const <LearnPracticeProgress>[];
    LearnPracticeProgress? latest;
    for (final item in progress) {
      if (item.status == LearnPracticeStatus.inProgress &&
          item.totalQuestions > 0) {
        latest = item;
        break;
      }
    }
    if (latest == null) return fallback;

    final topicId = latest.topicId;
    final english = learnPracticeTopicById(topicId);
    var title = english?.title;
    if (title == null) {
      for (final lesson in polityLearnSubjectFor(language).lessons) {
        if (lesson.id == topicId) title = lesson.title;
      }
    }
    if (title == null) return fallback;

    final copy = learnUiCopy(language);
    final subject = english == null
        ? learnGeneralKnowledgeSubjects.first
        : learnAptitudeSubjects.first;
    final current = latest.currentQuestion.clamp(0, latest.totalQuestions);

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subject.name.of(language),
          style: const TextStyle(
            color: Color(0xFFC9D3E0),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    final bar = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          copy.answeredOf(current, latest.totalQuestions),
          style: const TextStyle(
            color: Color(0xFFDDE4EC),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: current / latest.totalQuestions,
            backgroundColor: const Color(0xFF34496A),
            color: learnAmberColor,
          ),
        ),
      ],
    );
    final button = FilledButton(
      key: const Key('learn-resume'),
      onPressed: () => openLearnPractice(context, ref, topicId),
      style: FilledButton.styleFrom(
        minimumSize: const Size(96, 46),
        backgroundColor: learnAmberColor,
        foregroundColor: learnInkColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        copy.resume,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
      ),
    );
    final large = compact || MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 0 : 18),
      child: Container(
        key: const Key('learn-resume-card'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: learnInkColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            details,
            const SizedBox(height: 12),
            if (large) ...[
              bar,
              const SizedBox(height: 14),
              button,
            ] else
              Row(
                children: [
                  Expanded(child: bar),
                  const SizedBox(width: 14),
                  button,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class LearnSubjectShelf extends ConsumerStatefulWidget {
  const LearnSubjectShelf({super.key});

  @override
  ConsumerState<LearnSubjectShelf> createState() => _ShelfState();
}

class _ShelfState extends ConsumerState<LearnSubjectShelf> {
  int filter = 0;

  @override
  Widget build(BuildContext context) {
    final language =
        ref.watch(questionLanguageProvider).value ?? QuestionLanguage.english;
    final copy = learnUiCopy(language);
    return Column(
      key: const Key('learn-subject-shelf'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudyTabs([
          const LearnText('All', 'सभी', 'ਸਾਰੇ').of(language),
          copy.generalKnowledge, copy.aptitudeAndLanguage,
        ], filter, (i) => setState(() => filter = i)),
        const SizedBox(height: 12),
        if (filter != 2) ...[
          _ShelfHeading(copy.generalKnowledge),
          _TileGrid(
            subjects: learnGeneralKnowledgeSubjects.where((s) => s.id != 'punjab').toList(),
            language: language, copy: copy,
          ),
          const SizedBox(height: 10),
          for (final tile in learnGeneralKnowledgeSubjects.where((s) => s.id == 'punjab'))
            _SubjectTile(subject: tile, language: language, copy: copy),
          const SizedBox(height: 18),
        ],
        if (filter != 1) ...[
          _ShelfHeading(copy.aptitudeAndLanguage),
          _TileGrid(subjects: learnAptitudeSubjects, language: language, copy: copy),
        ],
      ],
    );
  }
}

class _ShelfHeading extends StatelessWidget {
  const _ShelfHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          color: learnTextColor,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({
    required this.subjects,
    required this.language,
    required this.copy,
  });

  final List<LearnSubjectTile> subjects;
  final QuestionLanguage language;
  final LearnUiCopy copy;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final limit = subjects.length == 3 ? 3 : 4;
        final columns = (constraints.maxWidth / (79 * scale)).floor().clamp(1, limit).toInt();
        return Column(
          children: [
            for (var start = 0; start < subjects.length; start += columns) ...[
              if (start > 0) const SizedBox(height: 10),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) const SizedBox(width: 10),
                      Expanded(
                        child: i < subjects.length
                            ? _SubjectTile(
                                subject: subjects[i],
                                language: language,
                                copy: copy,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({
    required this.subject,
    required this.language,
    required this.copy,
  });

  final LearnSubjectTile subject;
  final QuestionLanguage language;
  final LearnUiCopy copy;

  @override
  Widget build(BuildContext context) {
    final open = subject.isOpen;
    final featured = subject.id == 'punjab';
    final color = switch (subject.id) {
      'polity' || 'computer' => const Color(0xFF2563EB),
      'geography' || 'environment' => const Color(0xFF047857),
      'history' || 'punjab' => const Color(0xFFB45309),
      'science' || 'reasoning' => const Color(0xFF7C3AED),
      'economy' || 'maths' => const Color(0xFFBE185D),
      _ => const Color(0xFF0E7490),
    };
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: open,
      enabled: open,
      child: Material(
        color: featured ? const Color(0xFFFFF6DB) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: learnLineColor),
        ),
        child: InkWell(
          key: Key('learn-subject-${subject.id}'),
          borderRadius: radius,
          onTap: open
              ? () => context.push('/learn-subject?id=${subject.id}')
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
            child: Flex(
              direction: featured ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (featured) const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(color: color.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(13)),
                  padding: const EdgeInsets.all(10),
                  child: Icon(subject.icon, size: 22, color: color),
                ),
                SizedBox(width: featured ? 12 : 0, height: 9),
                Flexible(fit: FlexFit.loose, child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: featured ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    Text(subject.name.of(language), textAlign: TextAlign.center,
                      style: studyTitle.copyWith(fontSize: featured ? 16 : 12)),
                    const SizedBox(height: 3),
                    Text(switch (subject.content) {
                      LearnSubjectContent.notesAndPractice => copy.notesAndPractice,
                      LearnSubjectContent.practice => copy.practice,
                      LearnSubjectContent.comingSoon => copy.comingSoon,
                    }, textAlign: TextAlign.center,
                      style: const TextStyle(color: learnMutedColor, fontSize: 10,
                        fontWeight: FontWeight.w600)),
                  ],
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
