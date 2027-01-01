import '../../../shared/widgets/study_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/network_failure_view.dart';
import '../../learn/domain/learning_resource.dart';
import '../../learn/presentation/providers/learning_resources_providers.dart';
import '../domain/current_affairs_day.dart';
import 'providers/current_affairs_providers.dart';

enum _Tab { stories, quiz, pdf }

const _navy = Color(0xFF0F2147);
const _ink = Color(0xFF0F2147);
const _muted = Color(0xFF64748B);

const _languages = <(String, String, String)>[
  ('en', 'EN', 'English'),
  ('hi', 'हि', 'Hindi'),
  ('pa', 'ਪੰ', 'Punjabi'),
];

class CurrentAffairsScreen extends ConsumerStatefulWidget {
  const CurrentAffairsScreen({super.key, this.startQuiz = false});
  final bool startQuiz;

  @override
  ConsumerState<CurrentAffairsScreen> createState() =>
      _CurrentAffairsScreenState();
}

class _CurrentAffairsScreenState extends ConsumerState<CurrentAffairsScreen> {
  final _feedScroll = ScrollController();
  late _Tab _tab = widget.startQuiz ? _Tab.quiz : _Tab.stories;
  String? _date;
  String _topic = 'all';
  final _saved = <String>{};

  @override
  void dispose() {
    _feedScroll.dispose();
    super.dispose();
  }

  void _backToTop() {
    if (!_feedScroll.hasClients) return;
    if (MediaQuery.of(context).disableAnimations) {
      _feedScroll.jumpTo(0);
      return;
    }
    _feedScroll.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _refresh(String language) async {
    ref.invalidate(currentAffairsFeedProvider(language));
    try {
      await ref.read(currentAffairsFeedProvider(language).future);
    } catch (_) {
      // The screen renders its own recoverable error state.
    }
  }

  Future<void> _open(LearningResourceSummary resource) async {
    if (resource.hasInlineContent) {
      if (mounted) context.push('/learn-resource', extra: resource.id);
      return;
    }
    final url = resource.contentUrl;
    if (url != null &&
        await launchUrl(url, mode: LaunchMode.externalApplication)) {
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.caThisCurrentAffairsItemCould)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(currentAffairsLanguageCodeProvider);
    ref.listen(currentAffairsLanguageCodeProvider, (_, _) {
      setState(() { _topic = 'all'; _date = null; });
    });
    final feedAsync = ref.watch(currentAffairsFeedProvider(language));

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = ((constraints.maxWidth - 720) / 2)
              .clamp(16.0, double.infinity)
              .toDouble();
          return _buildFeed(context, feedAsync, language, gutter);
        },
      ),
    );
  }

  Widget _buildFeed(
    BuildContext context,
    AsyncValue<CurrentAffairsFeed> feedAsync,
    String language,
    double gutter,
  ) {
    return feedAsync.when(
      loading: () => const _LoadingState(),
      error: (error, stackTrace) => NetworkFailureView(
        error: error,
        fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs,
        onRetry: () => ref.invalidate(currentAffairsFeedProvider(language)),
      ),
      data: (feed) {
        final available = feed.days.map((entry) => entry.key).toList();
        final selected = _date != null && available.contains(_date)
            ? _date
            : (available.isEmpty ? null : available.first);
        final day = selected == null
            ? null
            : feed.days.firstWhere((entry) => entry.key == selected).value;

        final pdfs = feed.earlier.where((r) => r.format == LearningResourceFormat.pdf).toList()
          ..sort((a, b) => (b.contentDate ?? b.publishedAt ?? DateTime(1970))
            .compareTo(a.contentDate ?? a.publishedAt ?? DateTime(1970)));
        final archive = _tab == _Tab.pdf ? pdfs : feed.earlier
            .where((r) => r.format != LearningResourceFormat.pdf).toList();
        final quizId = day?.quiz?.id;
        final count = quizId == null ? null : ref.watch(currentAffairsQuizProvider(quizId)).value?.length;
        void selectDay(String value) => setState(() {
          _date = value;
          _topic = 'all';
        });
        final hasContent = feed.days.isNotEmpty || feed.earlier.isNotEmpty;
        final list = ListView(
          key: const Key('current-affairs-scroll'),
          controller: _feedScroll,
          primary: false,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            gutter,
            AppSpacing.sm,
            gutter,
            AppSpacing.xxl + (hasContent ? 56 : 0),
          ),
          children: [
            if (Scaffold.maybeOf(context)?.widget.appBar == null)
              const _Header(),
            const SizedBox(height: 6),
            if (!hasContent)
              const _EmptyState()
            else ...[
              _TabSwitch(tab: _tab, quizId: quizId, onChanged: (value) => setState(() => _tab = value)),
              const SizedBox(height: 16),
              if (_tab == _Tab.stories) ...[
                StudyPair(
                  _BriefAction(
                    quiz: true, badge: quizId == null ? 'QUIZ' : 'LIVE',
                    title: 'Daily CA Quiz',
                    subtitle: quizId == null ? 'No quiz for this day' : count == null ? 'Daily practice' :
                      '$count ${count == 1 ? "question" : "questions"}',
                    action: quizId == null ? 'View quizzes' : 'Start',
                    open: () => setState(() {
                      if (quizId == null) {
                        _date = feed.days.where((e) => e.value.quiz != null).firstOrNull?.key ?? selected;
                        _topic = 'all';
                      }
                      _tab = _Tab.quiz;
                    }),
                  ),
                  _BriefAction(
                    quiz: false, badge: 'MONTHLY',
                    title: pdfs.firstOrNull?.title ?? 'Monthly digest',
                    subtitle: pdfs.isEmpty ? 'No PDF published yet' : '${pdfs.first.languageCode.toUpperCase()} · PDF',
                    action: pdfs.isEmpty ? 'View PDFs' : pdfs.first.contentUrl != null ? 'Download' : 'Open PDF',
                    open: () {
                      if (pdfs.isEmpty) { setState(() => _tab = _Tab.pdf); }
                      else { _open(pdfs.first); }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (selected != null && day != null)
                  _StoriesTab(
                    date: selected, day: day, days: available, selectDay: selectDay,
                    topic: _topic, language: language, saved: _saved,
                    toggle: (id) => setState(() {
                      if (!_saved.add(id)) _saved.remove(id);
                    }),
                    onTopic: (value) => setState(() => _topic = value),
                  ),
              ] else if (_tab == _Tab.quiz) ...[
                if (selected != null) ...[
                  _DayStrip(days: available, selected: selected, onSelect: selectDay),
                  const SizedBox(height: 12),
                  _QuizTab(date: selected, quizId: quizId),
                ] else const _Note(title: 'No quiz yet', body: 'Check again after the next publication.'),
              ] else if (pdfs.isEmpty)
                const _Note(title: 'No PDFs yet', body: 'Check again after the next publication.'),
              if (archive.isNotEmpty && _tab != _Tab.quiz) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  _tab == _Tab.pdf ? 'PDFs' : 'Earlier briefings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < archive.length; i++) ...[
                  _CurrentAffairsCard(
                    resource: archive[i],
                    onTap: () => _open(archive[i]),
                  ),
                  if (i != archive.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ],
          ],
        );

        final topLabel = switch (Localizations.localeOf(context).languageCode) {
          'hi' => 'ऊपर जाएँ',
          'pa' => 'ਉੱਪਰ ਜਾਓ',
          _ => 'Back to top',
        };
        return Stack(
          fit: StackFit.expand,
          children: [
            RefreshIndicator(
              onRefresh: () => _refresh(language),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: false,
                ),
                child: Scrollbar(
                  key: const Key('current-affairs-scrollbar'),
                  controller: _feedScroll,
                  thumbVisibility: true,
                  interactive: true,
                  thickness: 8,
                  radius: const Radius.circular(8),
                  child: list,
                ),
              ),
            ),
            PositionedDirectional(
              end: 18,
              bottom: 14,
              child: AnimatedBuilder(
                animation: _feedScroll,
                builder: (context, child) =>
                    _feedScroll.hasClients && _feedScroll.offset >= 220
                    ? child!
                    : const SizedBox.shrink(),
                child: FloatingActionButton.small(
                  key: const Key('current-affairs-back-to-top'),
                  heroTag: null,
                  tooltip: topLabel,
                  onPressed: _backToTop,
                  child: const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => const Row(
    key: Key('current-affairs-header'), children: [
      Expanded(child: Text('Current Affairs', style: studyTitle)),
      BriefControls(),
    ]);
}

class BriefControls extends ConsumerWidget {
  const BriefControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(currentAffairsLanguageCodeProvider);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const _ReadingSizeButton(),
      PopupMenuButton<String>(
        tooltip: 'Story language',
        onSelected: ref.read(currentAffairsLanguageProvider.notifier).select,
        itemBuilder: (_) => [
          for (final (code, _, name) in _languages)
            CheckedPopupMenuItem(key: Key('current-affairs-language-$code'),
              checked: language == code, value: code, child: Text(name)),
        ],
        child: _FilterPill(Text(language.toUpperCase(), style: studyTitle.copyWith(fontSize: 12))),
      ),
    ]);
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill(this.label);
  final Widget label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
      border: Border.all(color: studyLine)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: label), const SizedBox(width: 4), const Icon(Icons.expand_more, size: 15),
    ]),
  );
}

class _BriefAction extends StatelessWidget {
  const _BriefAction({required this.quiz, required this.badge, required this.title,
    required this.subtitle, required this.action, required this.open});
  final bool quiz;
  final String badge, title, subtitle, action;
  final VoidCallback open;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(child: Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: quiz ? studyNavy : const Color(0xFFFEF7E0),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: quiz ? studyNavy : const Color(0xFFFDE68A))),
    child: Stack(fit: StackFit.passthrough, children: [
      if (quiz) const Positioned(right: -30, top: 0,
        child: CustomPaint(size: Size(136,84), painter: Parliament())),
      Padding(padding: const EdgeInsets.all(13), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 5, runSpacing: 4, children: [
            _Tag(badge, quiz ? const Color(0xFF91FBD6) : studyNavy, quiz ? const Color(0xFF164663) : studyAmber),
            _Tag(quiz ? 'DAILY' : 'PDF', quiz ? Colors.white : const Color(0xFF047857),
              quiz ? Colors.white12 : const Color(0xFFD1FAE5)),
          ]),
          const SizedBox(height: 9),
          Text(title, style: studyTitle.copyWith(fontSize: 15, color: quiz ? Colors.white : studyNavy),
            maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(fontSize: 11, color: quiz ? const Color(0xFFBFDBFE) : const Color(0xFF78350F))),
          const Spacer(),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: open,
            iconAlignment: IconAlignment.end, icon: Icon(quiz ? Icons.play_arrow_rounded : Icons.download, size: 15),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0,34), padding: const EdgeInsets.symmetric(horizontal: 5),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap, shape: const StadiumBorder(),
              backgroundColor: quiz ? studyAmber : studyNavy, foregroundColor: quiz ? studyNavy : Colors.white,
              textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
            label: Text(action)),
        ],
      )),
    ]),
  ));
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color, this.bg);
  final String label;
  final Color color, bg;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
  );
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.days, required this.selected, required this.onSelect});
  final List<String> days;
  final String selected;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) {
    final i = days.indexOf(selected);
    final date = DateTime.tryParse(selected);
    Widget arrow(int next, IconData icon) {
      final valid = next >= 0 && next < days.length;
      return IconButton(key: valid ? Key('current-affairs-day-${days[next]}') : null,
        tooltip: next > i ? 'Previous day' : 'Next day',
        constraints: const BoxConstraints.tightFor(width: 36,height: 36),
        padding: EdgeInsets.zero, icon: Icon(icon,size: 18),
        onPressed: valid ? () => onSelect(days[next]) : null);
    }
    return Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24),
      border: Border.all(color: studyLine)), child: Row(mainAxisSize: MainAxisSize.min, children: [
        arrow(i+1, Icons.chevron_left),
        Flexible(child: Text(date == null ? selected : '${date.day} ${_month(date)} ${date.year}',
          textAlign: TextAlign.center, style: studyTitle.copyWith(fontSize: 12))),
        arrow(i-1, Icons.chevron_right),
      ]));
  }
}

class _TabSwitch extends StatelessWidget {
  const _TabSwitch({
    required this.tab,
    required this.quizId,
    required this.onChanged,
  });

  final _Tab tab;
  final String? quizId;
  final ValueChanged<_Tab> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget item(_Tab value, String label) {
      final on = tab == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          excludeSemantics: true,
          label: label,
          child: InkWell(
            key: Key('current-affairs-tab-${value.name}'),
            borderRadius: BorderRadius.circular(22),
            onTap: () => onChanged(value),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? studyNavy : Colors.white, border: Border.all(color: on ? studyNavy : studyLine),
                borderRadius: BorderRadius.circular(22),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: _ink.withValues(alpha: .14),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label, textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.white : _muted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          item(_Tab.stories, 'Daily brief'),
          const SizedBox(width: 4),
          item(_Tab.quiz, 'Quizzes'),
          const SizedBox(width: 4),
          item(_Tab.pdf, 'Monthly PDFs'),
        ],
      ),
    );
  }
}

class _ReadingSizeButton extends ConsumerWidget {
  const _ReadingSizeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(currentAffairsReadingSizeProvider);
    final (tooltip, standard, large, extraLarge) =
        switch (Localizations.localeOf(context).languageCode) {
          'hi' => ('अक्षर का आकार', 'सामान्य', 'बड़ा', 'बहुत बड़ा'),
          'pa' => ('ਅੱਖਰਾਂ ਦਾ ਆਕਾਰ', 'ਆਮ', 'ਵੱਡਾ', 'ਬਹੁਤ ਵੱਡਾ'),
          _ => ('Text size', 'Standard', 'Large', 'Extra large'),
        };
    final labels = [standard, large, extraLarge];

    return PopupMenuButton<CurrentAffairsTextSize>(
      key: const Key('current-affairs-text-size'),
      tooltip: tooltip,
      initialValue: size,
      onSelected: ref.read(currentAffairsReadingSizeProvider.notifier).select,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        foregroundColor: _navy,
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.text_fields),
      itemBuilder: (context) => [
        for (final option in CurrentAffairsTextSize.values)
          CheckedPopupMenuItem(
            key: Key('current-affairs-size-${option.name}'),
            value: option,
            checked: option == size,
            child: Text(labels[option.index]),
          ),
      ],
    );
  }
}

class _ReadingCard extends ConsumerWidget {
  const _ReadingCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(currentAffairsReadingSizeProvider);
    final theme = Theme.of(context);
    // Scale reading styles, leaving Android's own text scaling in effect.
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontSizeFactor: size.factor),
      ),
      child: child,
    );
  }
}

class _StoriesTab extends ConsumerWidget {
  const _StoriesTab({
    required this.date,
    required this.day,
    required this.topic,
    required this.language,
    required this.onTopic,
    required this.days, required this.selectDay, required this.saved, required this.toggle,
  });

  final String date;
  final CurrentAffairsDay day;
  final String topic;
  final String language;
  final ValueChanged<String> onTopic;
  final List<String> days;
  final Set<String> saved;
  final ValueChanged<String> selectDay, toggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(currentAffairsReadingSizeProvider);
    final article = day.article;
    if (article == null) {
      return Column(children: [_DayStrip(days: days, selected: date, onSelect: selectDay),
        const _Note(title: 'No stories for this day', body: 'Pick another day.')]);
    }
    final storiesAsync = ref.watch(currentAffairsStoriesProvider(article.id));
    return storiesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => NetworkFailureView(
        error: error,
        fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs,
        onRetry: () =>
            ref.invalidate(learningResourceDetailProvider(article.id)),
      ),
      data: (stories) {
        final counts = <String, ({String label, int count})>{};
        for (final story in stories) {
          for (final key in story.topics) {
            final existing = counts[key];
            counts[key] = (
              label: story.labelFor(key),
              count: (existing?.count ?? 0) + 1,
            );
          }
        }
        String id(DayStory story) => '$language/$date/${story.title}';
        final shown = stories.where((s) => topic == 'all' ||
          (topic == 'saved' ? saved.contains(id(s)) : s.topics.contains(topic))).toList();
        final dayDate = DateTime.tryParse(date);
        final menu = {'all':'All topics', 'saved':'Saved',
          for (final e in counts.entries) e.key:'${e.value.label} (${e.value.count})'};
        final picker = PopupMenuButton<String>(
          key: const Key('current-affairs-topics'), onSelected: onTopic,
          itemBuilder: (_) => [for (final e in menu.entries)
            CheckedPopupMenuItem(key: Key('current-affairs-topic-${e.key}'),
              checked: topic == e.key, value: e.key, child: Text(e.value))],
          child: _FilterPill(Text(menu[topic] ?? 'All topics', style: studyTitle.copyWith(fontSize: 12))),
        );
        final stepper = _DayStrip(days: days, selected: date, onSelect: selectDay);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
            Wrap(spacing: 8, runSpacing: 6, children: [stepper, picker])
          else Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(flex: 3, child: stepper), const SizedBox(width: 8), Flexible(flex: 2, child: picker)]),
          const SizedBox(height: 12),
          if (shown.isEmpty) const _Note(title: 'No matching stories', body: 'Choose another topic or day.')
          else Material(color: Colors.white, clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: studyLine)),
            child: Column(children: [
              for (final (index,story) in shown.indexed) ...[
                if (index > 0) const Divider(height: 1,color: studyLine),
                InkWell(
                  onTap: () => showModalBottomSheet<void>(
                      context: context, useSafeArea: true, isScrollControlled: true,
                      showDragHandle: true,
                      builder: (sheetContext) => FractionallySizedBox(
                        heightFactor: .85,
                        child: SingleChildScrollView(padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            _ReadingCard(child: _StoryCard(story: story)),
                            const SizedBox(height: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: studyNavy),
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              child: Text(MaterialLocalizations.of(sheetContext).closeButtonLabel),
                            ),
                          ])),
                      ),
                    ),
                  child: Padding(padding: const EdgeInsets.fromLTRB(14,14,8,14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Wrap(spacing: 6,runSpacing: 4, children: [
                          for (final key in story.topics.take(2))
                            _Tag(story.labelFor(key), _topicLooks[key]?.ink ?? studyNavy,
                              _topicLooks[key]?.band ?? studyLine),
                          if (story.points.isNotEmpty)
                            _Tag('${story.points.length} ${story.points.length == 1 ? "fact" : "facts"}',
                              studyMuted, const Color(0xFFF1F5F9)),
                        ]),
                        const SizedBox(height: 5),
                        Text(story.title, style: studyTitle.copyWith(fontSize: 14 * size.factor)),
                        if (story.summary.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(story.summary, style: TextStyle(fontSize: 12 * size.factor,color: studyMuted,height:1.4),
                            maxLines: 3,overflow: TextOverflow.ellipsis),
                        ],
                      ])),
                      IconButton(tooltip: saved.contains(id(story)) ? 'Remove bookmark' : 'Save for this session',
                        onPressed: () => toggle(id(story)),
                        icon: Icon(saved.contains(id(story)) ? Icons.bookmark : Icons.bookmark_border,
                          color: saved.contains(id(story)) ? studyNavy : studyMuted, size: 19)),
                      const Padding(padding: EdgeInsets.only(top: 15),
                        child: Icon(Icons.chevron_right,size: 16,color: Color(0xFF94A3B8))),
                    ])),
                ),
              ],
            ])),
          const SizedBox(height: 10),
          Wrap(alignment: WrapAlignment.spaceBetween,spacing: 8,children: [
            Text(dayDate == null ? date : _longDay(dayDate),style: const TextStyle(fontSize: 12,color: studyMuted)),
            Text('${shown.length} ${shown.length == 1 ? "story" : "stories"}',
              style: const TextStyle(fontSize: 12,color: studyMuted)),
          ]),
        ]);
      },
    );
  }
}

class _TopicLook {
  const _TopicLook(this.icon, this.band, this.ink);
  final IconData icon;
  final Color band;
  final Color ink;
}

const _topicLooks = <String, _TopicLook>{
  'national': _TopicLook(
    Icons.flag_outlined,
    Color(0xFFE1EFFF),
    Color(0xFF0F2147),
  ),
  'economy_banking': _TopicLook(
    Icons.bar_chart_rounded,
    Color(0xFFDDF3E9),
    Color(0xFF0B5D4B),
  ),
  'international': _TopicLook(
    Icons.public_rounded,
    Color(0xFFE6E8FF),
    Color(0xFF3A3FA0),
  ),
  'sports': _TopicLook(
    Icons.emoji_events_outlined,
    Color(0xFFFFEFC7),
    Color(0xFF7A4B00),
  ),
  'science_tech': _TopicLook(
    Icons.science_outlined,
    Color(0xFFE0F4F8),
    Color(0xFF0B5A6B),
  ),
  'environment': _TopicLook(
    Icons.eco_outlined,
    Color(0xFFE4F4DC),
    Color(0xFF2F6B1E),
  ),
  'punjab': _TopicLook(
    Icons.location_on_outlined,
    Color(0xFFFFE9D6),
    Color(0xFF8A3F00),
  ),
  'defence_security': _TopicLook(
    Icons.shield_outlined,
    Color(0xFFE9EDF4),
    Color(0xFF33445C),
  ),
  'appointments': _TopicLook(
    Icons.badge_outlined,
    Color(0xFFEEF0FF),
    Color(0xFF3A3FA0),
  ),
  'awards': _TopicLook(
    Icons.military_tech_outlined,
    Color(0xFFFBE3EE),
    Color(0xFF9B2B63),
  ),
  'obituaries': _TopicLook(
    Icons.local_florist_outlined,
    Color(0xFFE9EDF4),
    Color(0xFF44546A),
  ),
  'schemes_policy': _TopicLook(
    Icons.account_balance_outlined,
    Color(0xFFE1EFFF),
    Color(0xFF0F2147),
  ),
  'reports_indices': _TopicLook(
    Icons.insights_outlined,
    Color(0xFFDDF3E9),
    Color(0xFF0B5D4B),
  ),
  'agreements': _TopicLook(
    Icons.handshake_outlined,
    Color(0xFFE6E8FF),
    Color(0xFF3A3FA0),
  ),
  'summits': _TopicLook(
    Icons.groups_outlined,
    Color(0xFFE6E8FF),
    Color(0xFF3A3FA0),
  ),
  'important_days': _TopicLook(
    Icons.event_outlined,
    Color(0xFFFFEFC7),
    Color(0xFF7A4B00),
  ),
};

const _plainLook = _TopicLook(
  Icons.article_outlined,
  Color(0xFFE9EDF4),
  Color(0xFF33445C),
);

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});

  final DayStory story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final first = story.topics.isEmpty ? null : story.topics.first;
    final look = (first == null ? null : _topicLooks[first]) ?? _plainLook;
    final label = first == null ? 'NEWS' : story.labelFor(first).toUpperCase();

    return Container(
      key: const Key('current-affairs-story'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: .07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: look.band,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(look.icon, size: 22, color: look.ink),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                      color: look.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                if (story.image case final photo?) _StoryPhoto(photo: photo),
                if (story.summary.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    story.summary,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF33445C),
                      height: 1.55,
                    ),
                  ),
                ],
                if (story.points.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final point in story.points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, right: 10),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: look.ink,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              point,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: _ink,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (story.quickFacts case final facts?) ...[
                  const SizedBox(height: 4),
                  _StoryQuickFacts(facts: facts),
                ],
                for (final note in story.more) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F4F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.label.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .6,
                            color: _muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          note.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: _ink,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryPhoto extends StatelessWidget {
  const _StoryPhoto({required this.photo});

  final DayStoryImage photo;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Image.network(
      photo.url,
      fit: BoxFit.cover,
      excludeFromSemantics: photo.caption.isNotEmpty,
      frameBuilder: (context, child, frame, loadedSynchronously) {
        if (frame == null && !loadedSynchronously) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(aspectRatio: 16 / 9, child: child),
              ),
              if (photo.caption.isNotEmpty || photo.credit.isNotEmpty) ...[
                const SizedBox(height: 6),
                if (photo.caption.isNotEmpty)
                  Text(photo.caption, style: style),
                if (photo.credit.isNotEmpty)
                  Text(photo.credit, style: style?.copyWith(color: _muted)),
              ],
            ],
          ),
        );
      },
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }
}

class _StoryQuickFacts extends StatelessWidget {
  const _StoryQuickFacts({required this.facts});

  final DayStoryFacts facts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            facts.name,
            style: theme.textTheme.titleSmall?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          for (final row in facts.rows) ...[
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: '${row.label}: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: row.text),
              ]),
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuizTab extends ConsumerWidget {
  const _QuizTab({required this.date, required this.quizId});

  final String date;
  final String? quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (quizId == null) {
      return const _Note(
        title: 'No quiz for this day',
        body:
            'The quiz appears here when questions are published with the day\'s stories.',
      );
    }
    final quizAsync = ref.watch(currentAffairsQuizProvider(quizId!));
    return quizAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => NetworkFailureView(
        error: error,
        fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs,
        onRetry: () => ref.invalidate(learningResourceDetailProvider(quizId!)),
      ),
      data: (questions) {
        if (questions.isEmpty) {
          return const _Note(
            title: 'No quiz for this day',
            body:
                'The quiz appears here when questions are published with the day\'s stories.',
          );
        }
        return Column(
          key: Key('current-affairs-quiz-$date'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final question in questions) ...[
              _ReadingCard(child: _QuizCard(question: question)),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _QuizCard extends StatefulWidget {
  const _QuizCard({required this.question});

  final QuizQuestion question;

  @override
  State<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<_QuizCard> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = widget.question;
    final answered = _picked != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question ${q.number}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: .6,
              color: _muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            q.question,
            style: theme.textTheme.titleMedium?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OptionTile(
                key: Key('quiz-${q.number}-option-$i'),
                letter: String.fromCharCode(65 + i),
                text: q.options[i],
                state: !answered
                    ? _OptionState.idle
                    : i == q.answer
                    ? _OptionState.correct
                    : i == _picked
                    ? _OptionState.wrong
                    : _OptionState.idle,
                onTap: answered ? null : () => setState(() => _picked = i),
              ),
            ),
          if (answered && q.explanation.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                q.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _ink,
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, mark) = switch (state) {
      _OptionState.correct => (
        const Color(0xFFEAF8F2),
        const Color(0xFF0B5D4B),
        'Correct',
      ),
      _OptionState.wrong => (
        const Color(0xFFFDECEC),
        const Color(0xFF9B1C1C),
        'Your answer',
      ),
      _OptionState.idle => (Colors.white, const Color(0xFFE5E9F0), null),
    };
    return Semantics(
      button: onTap != null,
      label: '$letter. $text${mark == null ? '' : '. $mark'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: state == _OptionState.idle ? _muted : border,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _ink,
                    height: 1.4,
                  ),
                ),
              ),
              if (mark != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    mark,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: border,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: _muted),
          ),
        ],
      ),
    );
  }
}

const _weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _month(DateTime d) => _months[d.month - 1];
String _longDay(DateTime d) =>
    '${_weekdaysLong[d.weekday - 1]}, ${d.day} ${_month(d)} ${d.year}';

class _CurrentAffairsCard extends StatelessWidget {
  const _CurrentAffairsCard({required this.resource, required this.onTap});

  final LearningResourceSummary resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = resource.contentDate ?? resource.publishedAt;
    final target = _targetLabel(resource);
    return Material(
      color: Colors.white,
      shadowColor: const Color(0xFF0F2147).withValues(alpha: .08),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE5E9F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEDBE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      resource.format == LearningResourceFormat.pdf
                          ? Icons.picture_as_pdf_outlined
                          : Icons.article_outlined,
                      color: const Color(0xFF0F2147),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (date != null) _Badge(label: _dateLabel(date)),
                        _Badge(
                          label: resource.format == LearningResourceFormat.pdf
                              ? 'PDF'
                              : 'ARTICLE',
                        ),
                        _Badge(label: resource.languageCode.toUpperCase()),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF0F2147),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                resource.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF0F2147),
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.25,
                ),
              ),
              if (resource.summary.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  resource.summary,
                  maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.5
                      ? 5
                      : 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.flag_outlined,
                    size: 17,
                    color: Color(0xFFD6A63D),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      target,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF526274),
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: const Color(0xFF526274),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const Key('current-affairs-empty'),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.newspaper_outlined,
            size: 42,
            color: Color(0xFF0F2147),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.caNoCurrentAffairsArePublished,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: const Color(0xFF0F2147),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.caNewPublishedUpdatesWillAppear,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          height: 255,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        for (var i = 0; i < 3; i++) ...[
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          if (i != 2) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

String _targetLabel(LearningResourceSummary resource) {
  if (resource.isGeneral) return 'All exams';
  if (resource.exams.isEmpty) return 'Selected exams';
  return resource.exams.take(2).map((exam) => exam.name).join(' · ');
}

String _dateLabel(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}
