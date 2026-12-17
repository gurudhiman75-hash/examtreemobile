import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/network_failure_view.dart';
import '../../learn/domain/learning_resource.dart';
import '../../learn/presentation/providers/learning_resources_providers.dart';
import '../domain/current_affairs_day.dart';
import 'providers/current_affairs_providers.dart';

enum _Tab { stories, quiz }

const _navy = Color(0xFF0B3A6F);
const _ink = Color(0xFF10264A);
const _muted = Color(0xFF5F6F82);

const _languages = <(String, String, String)>[
  ('en', 'EN', 'English'),
  ('hi', 'हि', 'Hindi'),
  ('pa', 'ਪੰ', 'Punjabi'),
];

class CurrentAffairsReader extends ConsumerStatefulWidget {
  const CurrentAffairsReader({super.key, this.initialDate, this.quiz = false, this.onAnswer});

  final String? initialDate;
  final bool quiz;
  final ValueChanged<String>? onAnswer;

  @override
  ConsumerState<CurrentAffairsReader> createState() =>
      _CurrentAffairsReaderState();
}

class _CurrentAffairsReaderState extends ConsumerState<CurrentAffairsReader> {
  final _feedScroll = ScrollController();
  late _Tab _tab = widget.quiz ? _Tab.quiz : _Tab.stories;
  late String? _date = widget.initialDate;
  String _topic = 'all';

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

  void _pickLanguage(String code) {
    ref.read(currentAffairsLanguageProvider.notifier).select(code);
    setState(() {
      _date = null;
      _topic = 'all';
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(currentAffairsLanguageCodeProvider);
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
            _Header(language: language, onLanguage: _pickLanguage),
            const SizedBox(height: AppSpacing.md),
            if (feed.days.isEmpty && feed.earlier.isEmpty)
              const _EmptyState()
            else ...[
              if (feed.days.isNotEmpty) ...[
                _DayStrip(
                  days: available,
                  selected: selected!,
                  onSelect: (value) => setState(() {
                    _date = value;
                    _topic = 'all';
                  }),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _TabSwitch(
                        tab: _tab,
                        quizId: day?.quiz?.id,
                        onChanged: (value) => setState(() => _tab = value),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const _ReadingSizeButton(),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (_tab == _Tab.stories)
                  _StoriesTab(
                    date: selected,
                    day: day!,
                    topic: _topic,
                    language: language,
                    onTopic: (value) => setState(() => _topic = value),
                    onQuiz: () => setState(() => _tab = _Tab.quiz),
                  )
                else
                  _QuizTab(
                    date: selected,
                    quizId: day?.quiz?.id,
                    onAnswer: () => widget.onAnswer?.call(selected),
                  ),
              ],
              if (feed.earlier.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Earlier briefings and PDFs',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < feed.earlier.length; i++) ...[
                  _CurrentAffairsCard(
                    resource: feed.earlier[i],
                    onTap: () => _open(feed.earlier[i]),
                  ),
                  if (i != feed.earlier.length - 1)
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
  const _Header({required this.language, required this.onLanguage});

  final String language;
  final ValueChanged<String> onLanguage;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('current-affairs-header'),
      children: [
        Expanded(
          child: Text(
            'Current Affairs',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Semantics(
          container: true,
          label: 'Story language',
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE4E9F1)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (code, badge, name) in _languages)
                  Semantics(
                    button: true,
                    selected: language == code,
                    label: name,
                    excludeSemantics: true,
                    child: InkWell(
                      key: Key('current-affairs-language-$code'),
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => onLanguage(code),
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 40,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: language == code ? _navy : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: language == code ? Colors.white : _ink,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<String> days;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final shown = days.take(14).toList(growable: false);
    final scaler = MediaQuery.textScalerOf(context);
    // Grows with the reader's text size so the day labels never clip.
    final stripHeight = (scaler.scale(13) + scaler.scale(16)) * 1.25 + 30;
    return SizedBox(
      height: stripHeight,
      child: ListView.separated(
        key: const Key('current-affairs-days'),
        scrollDirection: Axis.horizontal,
        itemCount: shown.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final key = shown[index];
          final date = DateTime.tryParse(key);
          final on = key == selected;
          return Semantics(
            button: true,
            selected: on,
            label: date == null ? key : _longDay(date),
            excludeSemantics: true,
            child: InkWell(
              key: Key('current-affairs-day-$key'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelect(key),
              child: Container(
                width: scaler.scale(76).clamp(76.0, double.infinity).toDouble(),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? _navy : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: on ? _navy : const Color(0xFFE4E9F1),
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        index == 0
                            ? 'Latest'
                            : (date == null ? '' : _weekday(date)),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: on ? const Color(0xFFD5E1F0) : _muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        date == null ? key : '${date.day} ${_month(date)}',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: on ? Colors.white : _ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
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
            borderRadius: BorderRadius.circular(11),
            onTap: () => onChanged(value),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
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
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: on ? _navy : _muted,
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
        color: const Color(0xFFE9EDF4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          item(_Tab.stories, 'Stories'),
          const SizedBox(width: 4),
          item(_Tab.quiz, 'Daily quiz'),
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
        backgroundColor: const Color(0xFFE9EDF4),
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
    required this.onQuiz,
  });

  final String date;
  final CurrentAffairsDay day;
  final String topic;
  final String language;
  final ValueChanged<String> onTopic;
  final VoidCallback onQuiz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final article = day.article;
    if (article == null) {
      return const _Note(
        title: 'No stories for this day',
        body: 'Pick another day.',
      );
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
        final shown = topic == 'all'
            ? stories
            : stories.where((s) => s.topics.contains(topic)).toList();
        final dayDate = DateTime.tryParse(date);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dayDate == null ? date : _longDay(dayDate),
              style: theme.textTheme.titleMedium?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${shown.length} ${shown.length == 1 ? 'story' : 'stories'}',
              style: theme.textTheme.bodySmall?.copyWith(color: _muted),
            ),
            if (counts.length > 1) ...[
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView(
                  key: const Key('current-affairs-topics'),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _TopicChip(
                      keyName: 'all',
                      label: 'All (${stories.length})',
                      on: topic == 'all',
                      onTap: () => onTopic('all'),
                    ),
                    for (final entry in counts.entries)
                      _TopicChip(
                        keyName: entry.key,
                        label: '${entry.value.label} (${entry.value.count})',
                        on: topic == entry.key,
                        onTap: () => onTopic(entry.key),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (shown.isEmpty)
              const _Note(
                title: 'No stories for this topic',
                body: 'Choose another topic or day.',
              )
            else
              for (final story in shown) ...[
                _ReadingCard(child: _StoryCard(story: story)),
                const SizedBox(height: AppSpacing.md),
              ],
            if (day.quiz != null) _QuizCta(onTap: onQuiz, quizId: day.quiz!.id),
          ],
        );
      },
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.keyName,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String keyName;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: on,
        excludeSemantics: true,
        label: label,
        child: InkWell(
          key: Key('current-affairs-topic-$keyName'),
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? _navy : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: on ? _navy : const Color(0xFFD7DFEA)),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: on ? Colors.white : _ink,
              ),
            ),
          ),
        ),
      ),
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
    Color(0xFF0B3A6F),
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
    Color(0xFF0B3A6F),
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

class _QuizCta extends ConsumerWidget {
  const _QuizCta({required this.onTap, required this.quizId});

  final VoidCallback onTap;
  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(currentAffairsQuizProvider(quizId)).value?.length;
    if (count == null || count == 0) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: 'Daily quiz, $count ${count == 1 ? 'question' : 'questions'}',
      excludeSemantics: true,
      child: InkWell(
        key: const Key('current-affairs-quiz-cta'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF031B3A), Color(0xFF063A70), Color(0xFF0B5D96)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD36B).withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.help_outline_rounded,
                  color: Color(0xFFFFD36B),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily quiz',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$count ${count == 1 ? 'question' : 'questions'} on these stories',
                      style: const TextStyle(
                        color: Color(0xFFD5E1F0),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFFFD36B)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizTab extends ConsumerWidget {
  const _QuizTab({required this.date, required this.quizId, required this.onAnswer});

  final VoidCallback onAnswer;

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
              _ReadingCard(child: _QuizCard(question: question, onAnswer: onAnswer)),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _QuizCard extends StatefulWidget {
  const _QuizCard({required this.question, required this.onAnswer});

  final VoidCallback onAnswer;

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
        border: Border.all(color: const Color(0xFFE4E9F1)),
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
                onTap: answered ? null : () {
                  setState(() => _picked = i);
                  widget.onAnswer();
                },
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
      _OptionState.idle => (Colors.white, const Color(0xFFE4E9F1), null),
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

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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

String _weekday(DateTime d) => _weekdays[d.weekday - 1];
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
      shadowColor: const Color(0xFF10264A).withValues(alpha: .08),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE3E9F1)),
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
                      color: const Color(0xFF0B3A6F),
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
                    color: Color(0xFF0B3A6F),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                resource.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF10264A),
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
            color: Color(0xFF0B3A6F),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.caNoCurrentAffairsArePublished,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: const Color(0xFF10264A),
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

class CurrentAffairsScreen extends ConsumerStatefulWidget {
  const CurrentAffairsScreen({super.key});

  @override
  ConsumerState<CurrentAffairsScreen> createState() => _HubState();
}

class _HubState extends ConsumerState<CurrentAffairsScreen> {
  final _saved = <String, Set<DayStory>>{};
  final _history = <String, Set<String>>{};
  static const _green = Color(0xff087863);
  static const _gold = Color(0xffffca31);
  static const _gap = SizedBox(height: 16);
  static const _bold = TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 18);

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

  void _read(String? date, {bool quiz = false}) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Compilations')),
        body: CurrentAffairsReader(
          initialDate: date,
          quiz: quiz,
          onAnswer: (day) {
            final code = ref.read(currentAffairsLanguageCodeProvider);
            final dates = _history.putIfAbsent(code, () => <String>{});
            dates..remove(day)..add(day);
          },
        ),
      ),
    ));
  }

  void _sheet(String title, List<Widget> items) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => FractionallySizedBox(
        heightFactor: .83,
        child: Column(children: [
          ListTile(
            title: Text(title, style: _bold),
            trailing: const CloseButton(),
          ),
          Expanded(child: ListView(
            padding: const EdgeInsets.all(16),
            children: items.isEmpty
                ? [const Text('Nothing here yet this session.')]
                : items,
          )),
        ]),
      ),
    );
  }

  void _story(DayStory story, Set<DayStory> saved) {
    _sheet('Highlight', [
      StatefulBuilder(builder: (_, update) {
        final marked = saved.any((s) => s.title == story.title);
        return TextButton.icon(
          icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
          label: Text(marked ? 'Remove from saved' : 'Save for this session'),
          onPressed: () => update(() {
            saved.removeWhere((s) => s.title == story.title);
            if (!marked) saved.add(story);
          }),
        );
      }),
      _ReadingCard(child: _StoryCard(story: story)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(currentAffairsLanguageCodeProvider);
    final provider = currentAffairsFeedProvider(code);
    return SafeArea(child: ref.watch(provider).when(
      loading: () => const _LoadingState(),
      error: (error, _) => NetworkFailureView(
        error: error,
        fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs,
        onRetry: () => ref.invalidate(provider),
      ),
      data: (feed) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentAffairsStoriesProvider);
          ref.invalidate(currentAffairsQuizProvider);
          try {
            ref.invalidate(provider);
            await ref.read(provider.future);
          } catch (_) {
            // The feed displays the retry view.
          }
        },
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 752),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Current Affairs', style: _bold.copyWith(fontSize: 23)),
                  DropdownButtonHideUnderline(child: DropdownButton<String>(
                    value: code,
                    items: [
                      for (final lang in _languages)
                        DropdownMenuItem(value: lang.$1, child: Text(lang.$3)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(currentAffairsLanguageProvider.notifier).select(value);
                      }
                    },
                  )),
                ],
              ),
              if (feed.days.isEmpty && feed.earlier.isEmpty)
                const _EmptyState()
              else
                ..._sections(feed, code),
            ],
          ),
        )),
      ),
    ));
  }

  List<Widget> _sections(CurrentAffairsFeed feed, String code) {
    final days = feed.days.where((d) => d.value.article != null).toList();
    final latest = days.firstOrNull;
    final quiz = feed.days.where((d) => d.value.quiz != null).firstOrNull;
    final saved = _saved.putIfAbsent(code, () => <DayStory>{});
    final stories = latest == null ? null : ref.watch(
      currentAffairsStoriesProvider(latest.value.article!.id),
    );
    final slides = stories?.value ?? const <DayStory>[];
    final count = quiz == null ? null : ref.watch(
      currentAffairsQuizProvider(quiz.value.quiz!.id),
    ).value?.length;
    final date = latest == null ? null : DateTime.parse(latest.key);
    final week = date == null ? null : DateTime(date.year, date.month, date.day - date.weekday + 1);
    final compact = MediaQuery.textScalerOf(context).scale(16) > 20 ||
        MediaQuery.sizeOf(context).width < 360;

    Widget edition(String name, String label, Color color, VoidCallback tap) {
      return Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xffdce3ee)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: tap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 36, height: 3, color: color),
              const SizedBox(height: 9),
              Text(name, style: const TextStyle(color: _muted)),
              Text(label, style: _bold.copyWith(fontSize: 15)),
              const SizedBox(height: 12),
              const Text('Read →', style: TextStyle(color: _green, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      );
    }

    Widget period(bool monthly) {
      final name = monthly ? 'Monthly' : 'Weekly';
      final packs = feed.earlier.where((r) =>
          r.publicCode.toUpperCase().contains(name.toUpperCase()) ||
          r.title.toLowerCase().contains(name.toLowerCase())).toList()
        ..sort((a, b) => b.publicCode.compareTo(a.publicCode));
      final stamp = packs.isEmpty ? null :
          RegExp(r'(\d{4})-?(\d{2})(?:-?(\d{2}))?').firstMatch(packs.first.publicCode);
      final start = monthly ? date == null ? null : DateTime(date.year, date.month) : week;
      final matching = days.where((d) => start != null && !DateTime.parse(d.key).isBefore(start));
      var label = 'Archive';
      if (packs.isNotEmpty) {
        final parsed = stamp == null ? null :
            DateTime.tryParse('${stamp[1]}-${stamp[2]}-${stamp[3] ?? "01"}');
        if (parsed != null) label = DateFormat(monthly ? 'MMMM' : 'd MMM').format(parsed);
      } else if (date != null && week != null) {
        label = monthly ? DateFormat.MMMM().format(date)
            : '${DateFormat(week.month == date.month ? "d" : "d MMM").format(week)}–${DateFormat("d MMM").format(date)}';
      }
      return edition(name, label, monthly ? Colors.amber : Colors.blue, () {
        if (packs.isEmpty && matching.isEmpty) {
          _read(null);
          return;
        }
        _sheet(name, [
          for (final item in packs)
            _CurrentAffairsCard(resource: item, onTap: () {
              Navigator.pop(context);
              _open(item);
            }),
          if (packs.isEmpty)
            for (final day in matching)
              ListTile(title: Text(_longDay(DateTime.parse(day.key))), onTap: () {
                Navigator.pop(context);
                _read(day.key);
              }),
        ]);
      });
    }

    final cards = [
      edition('Daily', date == null ? 'Archive' : DateFormat('d MMM').format(date),
          _green, () => _read(latest?.key)),
      period(false),
      period(true),
    ];

    return [
      Row(children: [
        const Expanded(child: Text('Highlights', style: _bold)),
        TextButton(onPressed: () => _read(latest?.key), child: const Text('View all →')),
      ]),
      if (stories?.isLoading == true)
        const LinearProgressIndicator()
      else if (slides.isNotEmpty)
        _Highlights(
          key: ValueKey((code, latest?.key, slides.length)),
          stories: slides.take(5).toList(),
          onTap: (story) => _story(story, saved),
        )
      else
        ListTile(
          title: Text(latest?.value.article?.title ?? 'Earlier briefings and PDFs'),
          onTap: () => _read(latest?.key),
        ),
      _gap,
      const Text('Compilations', style: _bold),
      const SizedBox(height: 10),
      if (compact)
        for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: 8), child: card)
      else
        IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final card in cards) ...[
            if (card != cards.first) const SizedBox(width: 7),
            Expanded(child: card),
          ],
        ])),
      _gap,
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xff0b2248), borderRadius: BorderRadius.circular(16)),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 10,
          children: [
            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Daily Quiz', style: _bold.copyWith(color: Colors.white, fontSize: 21)),
              Text(quiz == null ? 'No quiz published yet' :
                  [DateFormat('d MMM').format(DateTime.parse(quiz.key)),
                   if (count != null) '$count ${count == 1 ? "question" : "questions"}'].join(' • '),
                  style: const TextStyle(color: Colors.white)),
            ]),
            if (quiz != null && count != 0)
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                onPressed: () => _read(quiz.key, quiz: true),
                child: const Text('Start →'),
              ),
          ],
        ),
      ),
      _gap,
      const Text('Revision', style: _bold),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.tonalIcon(
          icon: const Icon(Icons.bookmark_border, color: _green),
          label: const Text('Saved items'),
          onPressed: () => _sheet('Saved items · This session', [
            for (final story in saved.toList().reversed)
              ListTile(title: Text(story.title), onTap: () {
                Navigator.pop(context);
                _story(story, saved);
              }),
          ]),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.history, color: Colors.blue),
          label: const Text('Quiz history'),
          onPressed: () => _sheet('Quiz history · This session', [
            for (final day in (_history[code] ?? <String>{}).toList().reversed)
              ListTile(title: Text(_longDay(DateTime.parse(day))), onTap: () {
                Navigator.pop(context);
                _read(day, quiz: true);
              }),
          ]),
        ),
      ]),
    ];
  }
}

class _Highlights extends StatefulWidget {
  const _Highlights({super.key, required this.stories, required this.onTap});
  final List<DayStory> stories;
  final ValueChanged<DayStory> onTap;

  @override
  State<_Highlights> createState() => _HighlightsState();
}

class _HighlightsState extends State<_Highlights> {
  late final _pages = PageController(viewportFraction: widget.stories.length > 1 ? .94 : 1);
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 88 + MediaQuery.textScalerOf(context).scale(92),
        child: PageView.builder(
          controller: _pages,
          padEnds: false,
          itemCount: widget.stories.length,
          onPageChanged: (index) => setState(() => _page = index),
          itemBuilder: (_, index) {
            final story = widget.stories[index];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                button: true,
                child: GestureDetector(
                  onTap: () => widget.onTap(story),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(fit: StackFit.expand, children: [
                      const ColoredBox(color: _navy),
                      if (story.image case final image?)
                        Image.network(image.url, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink()),
                      const DecoratedBox(decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xff081939), Color(0xbb081939), Color(0x22081939)]),
                      )),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: .82,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('IN FOCUS', style: TextStyle(color: _HubState._gold, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Text(story.title, maxLines: 3, overflow: TextOverflow.ellipsis,
                                style: _HubState._bold.copyWith(color: Colors.white, height: 1.2)),
                            const Spacer(),
                            const Text('Read more →', style: TextStyle(color: Colors.white)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      if (widget.stories.length > 1)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < widget.stories.length; i++)
            Container(
              margin: const EdgeInsets.fromLTRB(3, 10, 3, 0),
              width: i == _page ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(color: i == _page ? _ink : Colors.blueGrey.shade200,
                  borderRadius: BorderRadius.circular(4)),
            ),
        ]),
    ]);
  }
}
