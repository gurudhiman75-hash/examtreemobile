part of 'current_affairs_screen.dart';

enum _Shelf {
  highlights(Icons.wb_sunny_outlined, 'Daily highlights', 'दिन की सुर्खियाँ', 'ਦਿਨ ਦੀਆਂ ਸੁਰਖੀਆਂ'),
  breaking(Icons.bolt_outlined, 'Breaking news', 'ब्रेकिंग न्यूज़', 'ਬ੍ਰੇਕਿੰਗ ਨਿਊਜ਼'),
  daily(Icons.today_outlined, 'Daily editions', 'दैनिक अंक', 'ਰੋਜ਼ਾਨਾ ਅੰਕ'),
  weekly(Icons.date_range, 'Weekly compilations', 'साप्ताहिक संकलन', 'ਹਫ਼ਤਾਵਾਰੀ ਸੰਗ੍ਰਹਿ'),
  monthly(Icons.calendar_month_outlined, 'Monthly compilations', 'मासिक संकलन', 'ਮਹੀਨਾਵਾਰ ਸੰਗ੍ਰਹਿ'),
  quizzes(Icons.quiz_outlined, 'Quizzes', 'क्विज़', 'ਕੁਇਜ਼'),
  pdf(Icons.file_download_outlined, 'PDF downloads', 'पीडीएफ डाउनलोड', 'PDF ਡਾਊਨਲੋਡ');

  const _Shelf(this.icon, this.en, this.hi, this.pa);
  final IconData icon;
  final String en, hi, pa;
  String label(String language) => switch (language) {'hi' => hi, 'pa' => pa, _ => en};
}

class CurrentAffairsHub extends ConsumerWidget {
  const CurrentAffairsHub({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(currentAffairsLanguageCodeProvider);
    return SafeArea(child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(language: language, onLanguage: ref.read(currentAffairsLanguageProvider.notifier).select),
        const SizedBox(height: 16),
        for (final shelf in _Shelf.values)
          Card(child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Icon(shelf.icon, color: _navy),
            title: Text(shelf.label(language)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => _ShelfPage(shelf: shelf),
            )),
          )),
      ],
    ));
  }
}

class _ShelfPage extends ConsumerWidget {
  const _ShelfPage({required this.shelf});
  final _Shelf shelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(currentAffairsLanguageCodeProvider);
    final provider = currentAffairsFeedProvider(language);
    final empty = switch(language) {
      'hi' => 'यहाँ अभी कोई सामग्री प्रकाशित नहीं हुई है।',
      'pa' => 'ਇੱਥੇ ਹਾਲੇ ਕੋਈ ਸਮੱਗਰੀ ਪ੍ਰਕਾਸ਼ਿਤ ਨਹੀਂ ਹੋਈ।',
      _ => 'Nothing published here yet.',
    };
    void read(String date) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(appBar: AppBar(), body: CurrentAffairsScreen(
        initialDate: date, showQuiz: shelf == _Shelf.quizzes,
      )),
    ));
    return Scaffold(appBar: AppBar(title: Text(shelf.label(language))), body: ref.watch(provider).when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => NetworkFailureView(error: error,
        fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs, onRetry: () => ref.invalidate(provider)),
      data: (feed) {
        final rows = <Widget>[];
        final dates = feed.days.where((d) => shelf == _Shelf.quizzes ? d.value.quiz != null : d.value.article != null);
        if (shelf == _Shelf.highlights && dates.isNotEmpty) {
          final day = dates.first;
          final stories = currentAffairsStoriesProvider(day.value.article!.id);
          return ref.watch(stories).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => NetworkFailureView(error: error,
              fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs, onRetry: () => ref.invalidate(learningResourceDetailProvider(day.value.article!.id))),
            data: (items) => items.isEmpty ? Center(child: Text(empty)) : ListView(padding: const EdgeInsets.all(16), children: [
              Text(day.key, style: Theme.of(context).textTheme.titleMedium),
              for (final story in items) Card(child: ListTile(title: Text(story.title),
                subtitle: story.summary.isEmpty ? null : Text(story.summary))),
              TextButton(onPressed: () => read(day.key), child: Text(_Shelf.daily.label(language))),
            ]),
          );
        }
        if (shelf == _Shelf.pdf || shelf == _Shelf.breaking) {
          final breaking = RegExp(r'(?:^|[-_ ])breaking(?:$|[-_ ])|ब्रेकिंग|ਬ੍ਰੇਕਿੰਗ', caseSensitive: false);
          for (final item in feed.earlier.where((item) => shelf == _Shelf.pdf
              ? item.format == LearningResourceFormat.pdf && item.contentUrl != null
              : breaking.hasMatch('${item.publicCode} ${item.title}'))) {
            rows.add(ListTile(leading: Icon(shelf.icon), title: Text(item.title),
              onTap: () async {
                if (shelf != _Shelf.pdf && item.hasInlineContent) {
                  context.push('/learn-resource', extra: item.id);
                  return;
                }
                try {
                  if (item.contentUrl != null && await launchUrl(item.contentUrl!, mode: LaunchMode.externalApplication)) return;
                } catch (_) { /* Show the same recoverable message below. */ }
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.caThisCurrentAffairsItemCould)));
              }));
          }
        } else {
          final groups = <String,List<Widget>>{};
          for (final entry in dates) {
            final date = DateTime.parse(entry.key);
            final labels = MaterialLocalizations.of(context);
            final row = ListTile(title: Text(labels.formatFullDate(date)), trailing: const Icon(Icons.chevron_right), onTap: () => read(entry.key));
            if (shelf == _Shelf.weekly || shelf == _Shelf.monthly) {
              final start = DateTime(date.year,date.month,date.day - date.weekday + 1);
              final end = DateTime(start.year,start.month,start.day + 6);
              final group = shelf == _Shelf.monthly ? labels.formatMonthYear(date) : '${labels.formatMediumDate(start)} – ${labels.formatMediumDate(end)} · ${end.year}';
              groups.putIfAbsent(group, () => []).add(row);
            } else { rows.add(row); }
          }
          for (final group in groups.entries) {
            rows.add(ExpansionTile(title: Text(group.key), children: group.value));
          }
          if (shelf == _Shelf.daily) {
            for (final item in feed.earlier.where((r) => r.hasInlineContent)) {
              rows.add(ListTile(title: Text(item.title), onTap: () => context.push('/learn-resource', extra: item.id)));
            }
          }
        }
        return rows.isEmpty ? Center(child: Text(empty)) : ListView(padding: const EdgeInsets.all(12), children: rows);
      },
    ));
  }
}
