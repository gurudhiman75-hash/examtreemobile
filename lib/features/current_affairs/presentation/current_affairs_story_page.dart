part of 'current_affairs_screen.dart';

/// Full reading view for one story, opened from a compact feed card.
class _StoryPage extends StatelessWidget {
  const _StoryPage({required this.story});

  final DayStory story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final first = story.topics.isEmpty ? null : story.topics.first;
    final look = (first == null ? null : _topicLooks[first]) ?? _plainLook;
    final label = first == null ? 'NEWS' : story.labelFor(first).toUpperCase();

    return Scaffold(
      key: const Key('current-affairs-story-page'),
      appBar: AppBar(
        title: const Text('Story'),
        actions: const [
          _ReadingSizeButton(),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = ((constraints.maxWidth - 720) / 2)
                .clamp(16.0, double.infinity)
                .toDouble();
            return ListView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.sm,
                gutter,
                AppSpacing.xxl,
              ),
              children: [
                _ReadingCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopicTag(label: label, look: look),
                      const SizedBox(height: 12),
                      Text(
                        story.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                      if (story.image case final photo?)
                        _StoryPhoto(photo: photo),
                      if (story.summary.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          story.summary,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF33445C),
                            height: 1.6,
                          ),
                        ),
                      ],
                      if (story.points.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _RememberBox(points: story.points),
                      ],
                      if (story.quickFacts case final facts?) ...[
                        const SizedBox(height: 16),
                        _StoryQuickFacts(facts: facts),
                      ],
                      for (final note in story.more) ...[
                        const SizedBox(height: 12),
                        _StoryNote(note: note),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                OutlinedButton(
                  key: const Key('current-affairs-story-back'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: _navy,
                    side: const BorderSide(color: _navy, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Back to stories'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopicTag extends StatelessWidget {
  const _TopicTag({required this.label, required this.look});

  final String label;
  final _TopicLook look;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: look.band,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(look.icon, size: 16, color: look.ink)),
          const SizedBox(width: 6),
          Flexible(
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
    );
  }
}

/// The key points of a story, set apart as the part worth memorising.
class _RememberBox extends StatelessWidget {
  const _RememberBox({required this.points});

  final List<String> points;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF0B5D4B);
    final theme = Theme.of(context);
    return Container(
      key: const Key('current-affairs-remember'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: green.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REMEMBER THIS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: green,
            ),
          ),
          const SizedBox(height: 8),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8, right: 10),
                    child: SizedBox.square(
                      dimension: 7,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                        ),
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
      ),
    );
  }
}

class _StoryNote extends StatelessWidget {
  const _StoryNote({required this.note});

  final DayStoryNote note;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: _ink, height: 1.5),
          ),
        ],
      ),
    );
  }
}
