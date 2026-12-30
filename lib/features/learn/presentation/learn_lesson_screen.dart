import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../preferences/domain/question_language.dart';
import '../../preferences/presentation/providers/question_language_providers.dart';
import '../data/polity_learn_localizations.dart';
import '../domain/learn_lesson.dart';
import '../domain/learn_ui_copy.dart';
import 'learn_language_menu.dart';
import 'learn_style.dart';

class LearnLessonScreen extends ConsumerWidget {
  const LearnLessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language =
        ref.watch(questionLanguageProvider).value ?? QuestionLanguage.english;
    final copy = learnUiCopy(language);
    final subject = polityLearnSubjectFor(language);
    LearnLesson? lesson;
    for (final candidate in subject.lessons) {
      if (candidate.id == lessonId.trim().toUpperCase()) {
        lesson = candidate;
        break;
      }
    }

    if (lesson == null || !lesson.isReady) {
      return Scaffold(
        appBar: AppBar(title: Text(copy.learn)),
        body: Center(child: Text(copy.unavailable)),
      );
    }

    final resolvedLesson = lesson;
    return Scaffold(
      backgroundColor: learnPageColor,
      appBar: AppBar(
        title: Text(
          copy.notes,
          style: const TextStyle(
            color: learnTextColor,
            fontFamily: AppTypography.fontFamily,
            fontFamilyFallback: AppTypography.fontFamilyFallback,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LearnLanguageMenu(
              selected:
                  ref.watch(questionLanguageProvider).value ??
                  QuestionLanguage.english,
            ),
          ),
        ],
        backgroundColor: learnPageColor,
        foregroundColor: const Color(0xFF10264A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: learnLineColor)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: FilledButton(
            key: const Key('learn-lesson-practice'),
            onPressed: () => openLearnPractice(context, ref, resolvedLesson.id),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: learnInkColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text(
              copy.practiceThisTopic,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            12,
            AppSpacing.sm,
            12,
            AppSpacing.xxl,
          ),
          children: [
            _LessonHeader(
              lesson: resolvedLesson,
              subject: subject.title,
              minutes: copy.minuteCount(resolvedLesson.estimatedMinutes),
            ),
            const SizedBox(height: 22),
            for (
              var index = 0;
              index < resolvedLesson.sections.length;
              index++
            ) ...[
              _LessonSection(
                section: resolvedLesson.sections[index],
                index: index,
              ),
              if (index != resolvedLesson.sections.length - 1)
                const SizedBox(height: 22),
            ],
            const SizedBox(height: 22),
            _HighlightPanel(
              title: copy.examFocus,
              icon: Icons.center_focus_strong_rounded,
              items: resolvedLesson.examFocus,
              background: const Color(0xFFFFF6DE),
              foreground: const Color(0xFF74500B),
              iconBackground: const Color(0xFFFFE7A8),
            ),
            const SizedBox(height: 12),
            _HighlightPanel(
              title: copy.quickRevision,
              icon: Icons.bolt_rounded,
              items: resolvedLesson.quickRevision,
              background: const Color(0xFFEAF4FF),
              foreground: const Color(0xFF164D7E),
              iconBackground: const Color(0xFFD4E9FF),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonHeader extends StatelessWidget {
  const _LessonHeader({
    required this.lesson,
    required this.subject,
    required this.minutes,
  });

  final LearnLesson lesson;
  final String subject;
  final String minutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
      decoration: BoxDecoration(
        color: learnInkColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF062D5C).withValues(alpha: .12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD36B).withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  subject,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFFFD36B),
                    fontWeight: FontWeight.w900,
                    letterSpacing: .45,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: Color(0xFFFFD36B),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    minutes,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: .86),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lesson.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              height: 1.12,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            lesson.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: .84),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonSection extends StatelessWidget {
  const _LessonSection({required this.section, required this.index});

  final LearnLessonSection section;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4ECF6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4FF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${index + 1}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF0B5D96),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  section.heading,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF10264A),
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.25,
                  ),
                ),
              ),
            ],
          ),
          for (final paragraph in section.paragraphs) ...[
            const SizedBox(height: 11),
            Text(
              paragraph,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF334155),
                height: 1.62,
              ),
            ),
          ],
          if (section.points.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final point in section.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFD4A73A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        point,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF334155),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (section.table != null) ...[
            const SizedBox(height: 12),
            _LessonTable(table: section.table!),
          ],
        ],
      ),
    );
  }
}

class _LessonTable extends StatelessWidget {
  const _LessonTable({required this.table});

  final LearnLessonTable table;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF0F5FA)),
          headingTextStyle: theme.textTheme.labelLarge?.copyWith(
            color: const Color(0xFF10264A),
            fontWeight: FontWeight.w900,
          ),
          dataTextStyle: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF334155),
          ),
          columns: [
            for (final header in table.headers) DataColumn(label: Text(header)),
          ],
          rows: [
            for (final row in table.rows)
              DataRow(cells: [for (final value in row) DataCell(Text(value))]),
          ],
        ),
      ),
    );
  }
}

class _HighlightPanel extends StatelessWidget {
  const _HighlightPanel({
    required this.title,
    required this.icon,
    required this.items,
    required this.background,
    required this.foreground,
    required this.iconBackground,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final Color background;
  final Color foreground;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: foreground.withValues(alpha: .09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: foreground, size: 20),
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: BoxDecoration(
                      color: foreground.withValues(alpha: .72),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
