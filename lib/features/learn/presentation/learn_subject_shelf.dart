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
    final copy = learnUiCopy(language);
    if (latest == null) {
      final lessons = polityLearnSubjectFor(language).lessons;
      if (lessons.isEmpty) return fallback;
      final done = progress.where((p) => p.status == LearnPracticeStatus.completed)
          .map((p) => p.topicId).toSet();
      final next = lessons.where((lesson) => !done.contains(lesson.id)).firstOrNull;
      final count = lessons.where((lesson) => done.contains(lesson.id)).length;
      return Padding(padding: EdgeInsets.only(bottom: compact ? 0 : 14),
        child: StudyHero(
          compact: compact, label: learnGeneralKnowledgeSubjects.first.name.of(language),
          title: (next ?? lessons.first).title,
          detail: '$count/${lessons.length} ${copy.done.toLowerCase()}',
          progress: count / lessons.length,
          action: count == 0 ? copy.start : next == null ? copy.notesAndPractice : copy.resume,
          open: () => context.push(next == null ? '/learn-subject?id=polity' :
              '/learn-lesson?id=${Uri.encodeQueryComponent(next.id)}'),
        ));
    }
    final topicId = latest.topicId;
    final english = learnPracticeTopicById(topicId);
    var title = english?.title;
    if (title == null) {
      for (final lesson in polityLearnSubjectFor(language).lessons) {
        if (lesson.id == topicId) title = lesson.title;
      }
    }
    if (title == null) return fallback;

    final subject = english == null
        ? learnGeneralKnowledgeSubjects.first
        : learnAptitudeSubjects.first;
    final current = latest.currentQuestion.clamp(0, latest.totalQuestions);

    return Padding(padding: EdgeInsets.only(bottom: compact ? 0 : 14),
      child: StudyHero(
        key: const Key('learn-resume-card'), buttonKey: const Key('learn-resume'),
        compact: compact, label: subject.name.of(language), title: title,
        progress: current / latest.totalQuestions, detail: copy.answeredOf(current, latest.totalQuestions),
        action: copy.resume, open: () => openLearnPractice(context, ref, topicId),
      ));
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
          copy.generalKnowledge, const LearnText('Aptitude', 'योग्यता', 'ਯੋਗਤਾ').of(language),
        ], filter, (i) => setState(() => filter = i)),
        const SizedBox(height: 12),
        if (filter != 2) ...[
          _ShelfHeading(copy.generalKnowledge, learnGeneralKnowledgeSubjects.length),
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
          _ShelfHeading(copy.aptitudeAndLanguage, learnAptitudeSubjects.length),
          _TileGrid(subjects: learnAptitudeSubjects, language: language, copy: copy),
        ],
      ],
    );
  }
}

class _ShelfHeading extends StatelessWidget {
  const _ShelfHeading(this.text, this.count);
  final int count;

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Expanded(child: Semantics(header: true, child: Text(text, style: studyTitle.copyWith(fontSize: 16)))),
      Text('$count subjects', style: const TextStyle(fontSize: 12, color: studyMuted)),
    ]),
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
        final columns = subjects.length == 3
            ? (constraints.maxWidth / (92 * scale)).floor().clamp(1, 3).toInt()
            : constraints.maxWidth >= 302 * scale ? 2 : 1;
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
    final row = learnGeneralKnowledgeSubjects.contains(subject);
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
        color: featured ? const Color(0xFFFEF7E0) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: featured ? const Color(0xFFFDE68A) : learnLineColor),
        ),
        child: InkWell(
          key: Key('learn-subject-${subject.id}'),
          borderRadius: radius,
          onTap: open
              ? () => context.push('/learn-subject?id=${subject.id}')
              : null,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: row ? 9 : 5),
            child: Flex(
              direction: row ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  decoration: BoxDecoration(color: color.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(13)),
                  padding: const EdgeInsets.all(8),
                  child: Icon(subject.icon, size: row ? 21 : 18, color: color),
                ),
                SizedBox(width: row ? 8 : 0, height: 8),
                Flexible(fit: row ? FlexFit.tight : FlexFit.loose, child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: row ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    Text(subject.name.of(language), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: row ? TextAlign.start : TextAlign.center,
                      style: studyTitle.copyWith(fontSize: row ? 13.5 : 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(switch (subject.content) {
                      LearnSubjectContent.notesAndPractice => copy.notesAndPractice,
                      LearnSubjectContent.practice => copy.practice,
                      LearnSubjectContent.comingSoon => copy.comingSoon,
                    }, textAlign: row ? TextAlign.start : TextAlign.center,
                      style: const TextStyle(color: learnMutedColor, fontSize: 11,
                        fontWeight: FontWeight.w600)),
                  ],
                )),
                if (row) Icon(featured ? Icons.arrow_forward_rounded : Icons.chevron_right_rounded,
                  size: 16, color: featured ? const Color(0xFFB45309) : const Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
