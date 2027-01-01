import '../../../shared/widgets/study_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../preferences/domain/question_language.dart';
import '../../preferences/presentation/providers/question_language_providers.dart';
import '../data/learn_practice_catalog.dart';
import '../data/learn_subject_catalog.dart';
import '../data/polity_learn_localizations.dart';
import '../domain/learn_practice_models.dart';
import '../domain/learn_ui_copy.dart';
import 'learn_language_menu.dart';
import 'learn_style.dart';
import 'providers/learn_practice_providers.dart';

class _Chapter {
  const _Chapter({
    required this.id,
    required this.title,
    this.minutes,
    this.isReady = true,
  });

  final String id;
  final String title;

  /// Reading time of the notes; null when the chapter has practice only.
  final int? minutes;
  final bool isReady;
}

class _ChapterGroup {
  const _ChapterGroup(this.name, this.chapters);

  final String name;
  final List<_Chapter> chapters;
}

/// One subject: its chapters in short groups, with a switch between notes and
/// practice when the subject has both.
class LearnSubjectScreen extends ConsumerStatefulWidget {
  const LearnSubjectScreen({
    super.key,
    required this.subjectId,
    this.startWithPractice = false,
  });

  final String subjectId;
  final bool startWithPractice;

  @override
  ConsumerState<LearnSubjectScreen> createState() => _LearnSubjectScreenState();
}

class _LearnSubjectScreenState extends ConsumerState<LearnSubjectScreen> {
  String _query = '';
  bool _searchOpen = false;
  int _filter = 0;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  late bool _practice = widget.startWithPractice;

  /// Groups the student opened or closed by hand, by position.
  final Map<int, bool> _opened = {};

  List<_ChapterGroup> _groups(QuestionLanguage language) {
    if (widget.subjectId == 'english') {
      return [
        _ChapterGroup(const LearnText('Topics', 'विषय', 'ਵਿਸ਼ੇ').of(language), [
          for (final topic in englishVocabularyPracticeTopics)
            _Chapter(id: topic.id, title: topic.title),
          _Chapter(
            id: 'english-grammar',
            title: const LearnText('Grammar', 'व्याकरण', 'ਵਿਆਕਰਨ').of(language),
            isReady: false,
          ),
          _Chapter(
            id: 'english-comprehension',
            title: const LearnText(
              'Comprehension',
              'गद्यांश',
              'ਪੈਰਾ-ਬੋਧ',
            ).of(language),
            isReady: false,
          ),
        ]),
      ];
    }
    final lessons = {
      for (final lesson in polityLearnSubjectFor(language).lessons)
        lesson.id: lesson,
    };
    return [
      for (final group in polityLessonGroups)
        _ChapterGroup(group.name.of(language), [
          for (final id in group.lessonIds)
            if (lessons[id] case final lesson?)
              _Chapter(
                id: id,
                title: lesson.title,
                minutes: lesson.estimatedMinutes,
              ),
        ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    LearnSubjectTile? subject;
    for (final tile in [
      ...learnGeneralKnowledgeSubjects,
      ...learnAptitudeSubjects,
    ]) {
      if (tile.id == widget.subjectId && tile.isOpen) subject = tile;
    }
    if (subject == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.learnSubModuleUnavailable)),
      );
    }

    final language =
        ref.watch(questionLanguageProvider).value ?? QuestionLanguage.english;
    final copy = learnUiCopy(language);
    final progress = {
      for (final item
          in ref.watch(learnPracticeProgressListProvider).value ??
              const <LearnPracticeProgress>[])
        item.topicId: item,
    };
    final all = _groups(language);
    final ready = all.expand((g) => g.chapters).where((c) => c.isReady);
    final completed = ready.where((c) =>
      progress[c.id]?.status == LearnPracticeStatus.completed).length;
    final next = ready.where((c) =>
      progress[c.id]?.status == LearnPracticeStatus.inProgress).firstOrNull ??
      ready.where((c) => progress[c.id]?.status != LearnPracticeStatus.completed).firstOrNull;
    final filtering = _query.isNotEmpty || _filter != 0;
    final groups = [
      for (final group in all)
        _ChapterGroup(group.name, group.chapters.where((c) {
          if (!c.title.toLowerCase().contains(_query)) return false;
          final status = progress[c.id]?.status;
          return _filter == 0 || (_filter == 1
              ? status == LearnPracticeStatus.inProgress
              : status == LearnPracticeStatus.completed);
        }).toList()),
    ];
    final hasNotes = subject.content == LearnSubjectContent.notesAndPractice;
    final practice = _practice || !hasNotes;

    // The first two groups with unfinished practice start open.
    final openByDefault = <int>{};
    for (var i = 0; i < groups.length && openByDefault.length < 2; i++) {
      if (groups[i].chapters.any(
        (chapter) =>
            progress[chapter.id]?.status != LearnPracticeStatus.completed,
      )) {
        openByDefault.add(i);
      }
    }

    void leave() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        context.go('/learn');
      }
    }

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && context.mounted) context.go('/learn');
      },
      child: Scaffold(
        backgroundColor: learnPageColor,
        appBar: AppBar(
          backgroundColor: learnPageColor,
          foregroundColor: learnTextColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            key: const Key('learn-subject-back'),
            tooltip: context.l10n.learnSubBack,
            onPressed: leave,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          titleSpacing: 4,
          title: Text(
            subject.name.of(language),
            style: const TextStyle(
              color: learnTextColor,
              fontFamily: AppTypography.fontFamily,
              fontFamilyFallback: AppTypography.fontFamilyFallback,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              icon: Icon(_searchOpen ? Icons.close : Icons.search),
              onPressed: () => setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) { _search.clear(); _query = ''; }
              }),
            ),
            if (hasNotes)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: LearnLanguageMenu(selected: language),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (ready.isNotEmpty) ...[
              Container(
                decoration: BoxDecoration(color: studyNavy, borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.menu_book_rounded, color: studyAmber, size: 22),
                    const SizedBox(width: 10),
                    Expanded(child: Text(subject.name.of(language), style: studyTitle.copyWith(color: Colors.white))),
                    Text('${(100 * completed / ready.length).round()}%',
                      style: studyTitle.copyWith(color: studyAmber)),
                  ]),
                  const SizedBox(height: 8),
                  Text('${copy.practice}  ·  $completed/${ready.length}',
                    style: studyTitle.copyWith(color: Colors.white)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: completed / ready.length, minHeight: 6,
                    color: studyAmber, backgroundColor: Colors.white24,
                    borderRadius: BorderRadius.circular(8)),
                  if (next != null) ...[
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: studyAmber,
                        foregroundColor: studyNavy),
                      onPressed: () => openLearnPractice(context, ref, next.id),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(progress[next.id] == null ? copy.practice : copy.resume),
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
            ],
            if (_searchOpen) TextField(
              autofocus: true, controller: _search,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: const LearnText('Search chapters', 'अध्याय खोजें', 'ਅਧਿਆਇ ਲੱਭੋ').of(language),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty ? null : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() { _search.clear(); _query = ''; }),
                ),
              ),
            ),
            StudyTabs([const LearnText('All', 'सभी', 'ਸਾਰੇ').of(language),
              const LearnText('In progress', 'जारी', 'ਜਾਰੀ').of(language), const LearnText('Completed', 'पूर्ण', 'ਮੁਕੰਮਲ').of(language)], _filter, (i) => setState(() => _filter = i)),
            if (groups.every((g) => g.chapters.isEmpty))
              Padding(padding: const EdgeInsets.all(16),
                child: Text(const LearnText('No matching chapters', 'कोई अध्याय नहीं मिला',
                  'ਕੋਈ ਅਧਿਆਇ ਨਹੀਂ ਮਿਲਿਆ').of(language))),
            if (hasNotes) ...[
              _NotesPracticeSwitch(
                copy: copy,
                practice: practice,
                onChanged: (value) => setState(() => _practice = value),
              ),
              const SizedBox(height: 18),
            ],
            for (var i = 0; i < groups.length; i++)
              if (groups[i].chapters.isNotEmpty) _GroupSection(
                index: i,
                group: groups[i],
                open:
                    filtering || groups.length == 1 ||
                    (_opened[i] ?? openByDefault.contains(i)),
                collapsible: !filtering && groups.length > 1,
                onToggle: (open) => setState(() => _opened[i] = open),
                rowBuilder: (chapter, last) => _ChapterRow(
                  chapter: chapter, number: all.expand((g) => g.chapters).toList().indexOf(chapter) + 1,
                  practice: practice,
                  progress: progress[chapter.id],
                  copy: copy,
                  last: last,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotesPracticeSwitch extends StatelessWidget {
  const _NotesPracticeSwitch({
    required this.copy,
    required this.practice,
    required this.onChanged,
  });

  final LearnUiCopy copy;
  final bool practice;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget side(String label, bool value, Key key) {
      final selected = practice == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: Material(
            color: selected ? learnInkColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: key,
              onTap: () => onChanged(value),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF3B4A60),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      key: const Key('learn-notes-practice-switch'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: learnTrackColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          side(copy.notes, false, const Key('learn-switch-notes')),
          const SizedBox(width: 4),
          side(copy.practice, true, const Key('learn-switch-practice')),
        ],
      ),
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.index,
    required this.group,
    required this.open,
    required this.collapsible,
    required this.onToggle,
    required this.rowBuilder,
  });

  final int index;
  final _ChapterGroup group;
  final bool open;
  final bool collapsible;
  final ValueChanged<bool> onToggle;
  final Widget Function(_Chapter chapter, bool last) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    final heading = Row(
      children: [
        Expanded(
          child: Text(
            group.name,
            style: TextStyle(
              color: learnTextColor,
              fontSize: open ? 16 : 15,
              fontWeight: open ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
        if (collapsible)
          Icon(
            open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: learnMutedColor,
          ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: open ? 14 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            expanded: collapsible ? open : null,
            child: Material(
              color: open ? Colors.transparent : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: open
                    ? BorderSide.none
                    : const BorderSide(color: learnLineColor),
              ),
              child: InkWell(
                key: Key('learn-group-$index'),
                borderRadius: radius,
                onTap: collapsible ? () => onToggle(!open) : null,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: open ? 48 : 52),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: open ? 2 : 14,
                      vertical: 6,
                    ),
                    child: heading,
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Material(
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: const BorderSide(color: learnLineColor),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < group.chapters.length; i++)
                    rowBuilder(
                      group.chapters[i],
                      i == group.chapters.length - 1,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChapterRow extends ConsumerWidget {
  const _ChapterRow({
    required this.chapter, required this.number,
    required this.practice,
    required this.progress,
    required this.copy,
    required this.last,
  });

  final _Chapter chapter;
  final int number;
  final bool practice;
  final LearnPracticeProgress? progress;
  final LearnUiCopy copy;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = progress?.status == LearnPracticeStatus.completed;
    final started = progress?.status == LearnPracticeStatus.inProgress;
    final side = !chapter.isReady
        ? copy.comingSoon
        : !practice
        ? copy.minuteCount(chapter.minutes ?? 0)
        : done
        ? copy.done
        : started
        ? copy.answeredOf(progress!.currentQuestion, progress!.totalQuestions)
        : copy.start;

    return InkWell(
      key: Key('learn-chapter-${chapter.id}'),
      onTap: !chapter.isReady
          ? null
          : practice
          ? () => openLearnPractice(context, ref, chapter.id)
          : () => context.push(
              '/learn-lesson?id=${Uri.encodeQueryComponent(chapter.id)}',
            ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: Color(0xFFE5E9F0))),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 16, backgroundColor: done ? const Color(0xFFDCFCE7) :
                started ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
              child: done ? const Icon(Icons.check, size: 16, color: learnDoneColor) :
                FittedBox(child: Text(number.toString().padLeft(2,'0'), style: studyTitle.copyWith(fontSize: 12)))),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                chapter.title,
                style: TextStyle(
                  color: chapter.isReady ? learnTextColor : learnMutedColor,
                  fontSize: 14.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              side,
              style: TextStyle(
                color: practice && done ? learnDoneColor : learnMutedColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            if (chapter.isReady)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF8A93A1),
              ),
          ],
        ),
      ),
    );
  }
}
