import '../domain/attempt_result_summary.dart';
import 'widgets/result_charts.dart';
import '../../../shared/widgets/study_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/result_model.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/network_failure_view.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../promotions/domain/promotion_campaign.dart';
import '../../promotions/presentation/providers/promotion_providers.dart';
import '../../promotions/presentation/widgets/promotion_carousel.dart';
import 'providers/result_providers.dart';
import 'result_history_filter.dart';
import '../../../l10n/l10n.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  late final TextEditingController _searchController;
  int _tab = 0;
  String _query = '';
  String? _selectedCategory;
  ResultSortOption _sort = ResultSortOption.newest;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _query.trim().isNotEmpty ||
      _selectedCategory != null ||
      _sort != ResultSortOption.newest;

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
      _sort = ResultSortOption.newest;
    });
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(userResultsProvider)
      ..invalidate(promotionsForPlacementProvider(PromotionPlacement.results));
    try {
      await ref.read(userResultsProvider.future);
    } catch (_) {
      // The provider owns its recoverable error state.
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(userResultsProvider);
    return SafeArea(
      child: resultsAsync.when(
        loading: () => const _ResultsLoadingView(),
        error: (error, stackTrace) => NetworkFailureView(
          error: error,
          fallbackTitle: context.l10n.resultsHistoryLoadFailed,
          onRetry: () => ref.invalidate(userResultsProvider),
        ),
        data: (results) => _buildHistory(context, results),
      ),
    );
  }

  Widget _buildHistory(BuildContext context, List<Result> results) {
    final categories = resultCategories(results);
    final selectedCategory = categories.contains(_selectedCategory)
        ? _selectedCategory
        : null;
    final filtered = filterAndSortResults(
      results: results,
      query: _query,
      category: selectedCategory,
      sort: _sort,
    );
    final latest = results.where((r) => selectedCategory == null ||
        r.category.trim() == selectedCategory).toList()..sort((a, b) => b.calculatedAt.compareTo(a.calculatedAt));
    final recent = latest.take(7).toList();
    final summary = ResultHistorySummary.fromResults(latest);
    final wrong = latest.expand((r) => r.questionReview).where((q) =>
      q.isAnswered && !q.isCorrect && q.correct >= 0 && q.correct < q.options.length).toList();
    final average = recent.isEmpty ? 0.0 : ResultHistorySummary.fromResults(recent).averageScore;
    final change = recent.isEmpty ? 0 : (recent.first.percentageScore - recent.last.percentageScore).round();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              16,
              AppSpacing.sm,
              16,
              AppSpacing.xxl,
            ),
            sliver: SliverList.list(
              children: [
                if (results.isEmpty) ...[
                  _EmptyResults(onExplore: () => context.go('/exams')),
                  const SizedBox(height: AppSpacing.md),
                  const PromotionPlacementView(
                    placement: PromotionPlacement.results,
                    compact: true,
                  ),
                ] else ...[
                  if (categories.length > 1 && _tab != 2)
                    Align(alignment: Alignment.centerRight, child: PopupMenuButton<String>(
                      tooltip: 'Filter results by exam',
                      onSelected: (value) => setState(() => _selectedCategory = value.isEmpty ? null : value),
                      itemBuilder: (_) => [for (final name in ['', ...categories])
                        CheckedPopupMenuItem(value: name, checked: name == (selectedCategory ?? ''),
                          child: Text(name.isEmpty ? 'All exams' : name))],
                      child: _Pill(selectedCategory ?? 'All exams', studyNavy, Colors.white, icon: Icons.expand_more),
                    )),
                  if (categories.length > 1 && _tab != 2) const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: studyLine),
                      borderRadius: BorderRadius.circular(26)),
                    child: Row(children: [
                      for (final (index, title) in const ['Overview','Subjects','Test history'].indexed)
                        Expanded(child: Semantics(selected: _tab == index, button: true,
                          child: InkWell(onTap: () => setState(() => _tab = index),
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(color: _tab == index ? studyNavy : Colors.transparent,
                                borderRadius: BorderRadius.circular(22)),
                              child: Text(title, textAlign: TextAlign.center,
                                style: studyTitle.copyWith(fontSize: 12,
                                  color: _tab == index ? Colors.white : studyMuted)),
                            )),
                        )),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  if (_tab == 1)
                    _SubjectScores(latest)
                  else if (_tab == 0) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: studyLine),
                      borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text('SCORE TREND · LAST ${recent.length} ${recent.length == 1 ? "TEST" : "TESTS"}',
                          style: const TextStyle(fontSize: 11, color: studyMuted,
                            letterSpacing: .6, fontWeight: FontWeight.w700))),
                        if (recent.length > 1)
                          _Pill('${change > 0 ? "+" : ""}$change pts',
                            change < 0 ? const Color(0xFFBE123C) : const Color(0xFF047857),
                            change < 0 ? const Color(0xFFFFF1F2) : const Color(0xFFECFDF5),
                            icon: change > 0 ? Icons.arrow_upward : change < 0 ? Icons.arrow_downward : Icons.remove),
                      ]),
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        Text('${average.round()}%', style: studyTitle.copyWith(fontSize: 24)),
                        const Text('Avg', style: TextStyle(fontSize: 14,color: studyMuted)),
                        if (recent.length > 1) _Pill('Best ${recent.map((r) => r.percentageScore).reduce((a,b) => a>b ? a : b).round()}%',
                          const Color(0xFF92400E), const Color(0xFFFEF3C7)),
                      ]),
                      if (recent.length > 1)
                        AttemptTrendChart(points: [
                          for (final r in recent.reversed)
                            TrendPoint(attemptId: r.attemptId, date: r.calculatedAt,
                              percentage: r.percentageScore, isCurrent: r == recent.first),
                        ])
                      else const Text('Complete another test to see your trend.',
                        style: TextStyle(fontSize: 12,color: studyMuted)),
                    ]),
                  ),
                  _PerformanceHero(
                    key: const Key('results-performance-snapshot'),
                    summary: summary, results: latest,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const PromotionPlacementView(
                    placement: PromotionPlacement.results,
                    compact: true,
                  ),
                  if (wrong.isNotEmpty) _MistakeBank(wrong),
                  Row(children: [
                    const Expanded(child: Text('Recent tests', style: studyTitle)),
                    TextButton.icon(onPressed: () => setState(() => _tab = 2),
                      iconAlignment: IconAlignment.end, icon: const Icon(Icons.arrow_forward,size: 14,color: studyNavy),
                      label: Text(context.l10n.homeSeeAll,style: studyTitle.copyWith(fontSize: 12))),
                  ]),
                  _ResultCard(result: recent.first),
                  ] else ...[
                  _HistoryToolsIntro(
                    hasFilters: _hasFilters,
                    onReset: _resetFilters,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Theme(
                    data: Theme.of(context).copyWith(
                      searchBarTheme: SearchBarThemeData(
                        elevation: const WidgetStatePropertyAll(0),
                        backgroundColor:
                            const WidgetStatePropertyAll(Colors.white),
                        side: const WidgetStatePropertyAll(
                          BorderSide(color: Color(0xFFDCE5EF)),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    child: SearchBar(
                    key: const Key('results-search'),
                    controller: _searchController,
                    hintText: context.l10n.resultsSearchHint,
                    leading: const Icon(Icons.search_rounded),
                    trailing: [
                      if (_query.isNotEmpty)
                        IconButton(
                          tooltip: context.l10n.clearSearch,
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                    ],
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _CategoryRail(
                      categories: categories,
                      selectedCategory: selectedCategory,
                      onChanged: (value) {
                        setState(() => _selectedCategory = value);
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: context.l10n.resultsAttemptHistory,
                    subtitle: filtered.length == results.length
                        ? '${results.length} completed ${results.length == 1 ? 'attempt' : 'attempts'}.'
                        : '${filtered.length} of ${results.length} shown.',
                    trailing: _SortButton(
                      value: _sort,
                      onChanged: (value) => setState(() => _sort = value),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (filtered.isEmpty)
                    _FilteredResultsEmpty(onReset: _resetFilters)
                  else
                    ...filtered.map(
                      (result) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ResultCard(result: result),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceHero extends StatelessWidget {
  const _PerformanceHero({super.key, required this.summary, required this.results});
  final ResultHistorySummary summary;
  final List<Result> results;

  @override
  Widget build(BuildContext context) {
    final times = results.expand((r) => r.questionReview)
        .map((q) => q.timeTakenSeconds).whereType<int>().where((n) => n > 0);
    final percentile = results.first.percentile;
    final metrics = [
      (Icons.track_changes, const Color(0xFF059669),
        percentile == null ? '${summary.averageAccuracy.round()}%' : '${percentile.round()}%ile',
        percentile == null ? context.l10n.resultAccuracy : 'Percentile'),
      (Icons.timer_outlined, const Color(0xFF2563EB),
        times.isEmpty ? '${summary.averageScore.round()}%' : '${(times.reduce((a,b) => a+b) / times.length).round()}s',
        times.isEmpty ? context.l10n.resultsAverageScore : 'Avg / Q'),
      (Icons.local_fire_department_outlined, const Color(0xFFD97706),
        '${summary.totalAttempts}', 'Tests done'),
    ];
    return Column(children: [
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (icon, color, value, label) in metrics)
          Expanded(child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: studyLine)),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Wrap(spacing: 5, runSpacing: 4, alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center, children: [
                Container(padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: color.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: color, size: 16)),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(value, style: studyTitle.copyWith(fontSize: 14)),
                  Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, color: studyMuted)),
                ]),
              ]),
          )),
      ])),

    ]);
  }
}

class _HistoryToolsIntro extends StatelessWidget {
  const _HistoryToolsIntro({
    required this.hasFilters,
    required this.onReset,
  });

  final bool hasFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.resultsFindAttempt,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF0F2147),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.3,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                context.l10n.resultsFindHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (hasFilters)
          TextButton(
            key: const Key('results-reset'),
            onPressed: onReset,
            child: Text(context.l10n.reset),
          ),
      ],
    );
  }
}

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    return SizedBox(
      height: largeText ? 58 : 42,
      child: ListView.separated(
        key: const Key('results-category-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final category = index == 0 ? null : categories[index - 1];
          final selected = category == selectedCategory;
          return ChoiceChip(
            label: Text(category ?? context.l10n.resultsAllExams),
            selected: selected,
            selectedColor: const Color(0xFF0F2147),
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected
                  ? const Color(0xFF0F2147)
                  : const Color(0xFFDCE5EF),
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF526274),
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
            onSelected: (_) => onChanged(category),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            color: const Color(0xFF0F2147),
            fontWeight: FontWeight.w900,
            letterSpacing: -.3,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    if (trailing == null) return copy;
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copy, const SizedBox(height: AppSpacing.xs), trailing!],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: copy),
        const SizedBox(width: AppSpacing.sm),
        trailing!,
      ],
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onChanged});

  final ResultSortOption value;
  final ValueChanged<ResultSortOption> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const Key('results-sort'),
      onPressed: () async {
        final selected = await showModalBottomSheet<ResultSortOption>(
          context: context,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.resultsSort,
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final option in ResultSortOption.values)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_sortLabel(context, option)),
                      trailing: option == value
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: const Color(0xFF0F2147),
                            )
                          : null,
                      onTap: () => Navigator.pop(sheetContext, option),
                    ),
                ],
              ),
            ),
          ),
        );
        if (selected != null) onChanged(selected);
      },
      icon: const Icon(Icons.swap_vert_rounded, size: 18),
      label: Text(_sortLabel(context, value)),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label,this.ink,this.color,{this.icon});
  final IconData? icon;
  final String label;
  final Color ink,color;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: color,borderRadius: BorderRadius.circular(16)),
    padding: const EdgeInsets.symmetric(horizontal: 9,vertical: 4),
    child: Row(mainAxisSize: MainAxisSize.min,children: [
      Flexible(child: Text(label,style: TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:ink))),
      if (icon != null) ...[const SizedBox(width: 3), Icon(icon,size: 14,color: ink)],
    ]),
  );
}

class _MistakeBank extends StatelessWidget {
  const _MistakeBank(this.questions);
  final List<ResultQuestionReview> questions;
  @override
  Widget build(BuildContext context) {
    final subjects = <String,int>{};
    for (final q in questions) {
      if (q.section.trim().isNotEmpty) subjects.update(q.section,(n) => n+1,ifAbsent: () => 1);
    }
    final names = subjects.keys.toList()..sort((a,b) => subjects[b]!.compareTo(subjects[a]!));
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
      const _Pill('MISTAKE BANK',Color(0xFF881337),Color(0xFFFECDD3)),
      const SizedBox(height: 6),
      Text('${questions.length} Incorrect ${questions.length == 1 ? "Question" : "Questions"}',
        style: studyTitle.copyWith(fontSize: 15,color: Colors.white)),
      const SizedBox(height: 3),
      Text(names.isEmpty ? 'Review missed questions' : names.take(2).join(' · '),
        style: const TextStyle(fontSize: 12,color: Color(0xFFBFDBFE))),
    ]);
    final retry = FilledButton.icon(
      style: FilledButton.styleFrom(shape: const StadiumBorder(),backgroundColor: studyAmber,
        foregroundColor: studyNavy,minimumSize: const Size(90,36),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
      onPressed: () => showModalBottomSheet<void>(
        context: context, isScrollControlled: true,useSafeArea: true,showDragHandle: true,
        builder: (_) => _RetryQuestions(questions)),
      iconAlignment: IconAlignment.end,icon: const Icon(Icons.play_arrow,size: 15),label: const Text('Retry All'),
    );
    return Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: studyNavy,borderRadius: BorderRadius.circular(16)),
      child: MediaQuery.textScalerOf(context).scale(1)>1.3
        ? Column(children: [info,retry])
        : Row(children: [Expanded(child: info),const SizedBox(width: 8),retry]));
  }
}

class _RetryQuestions extends StatefulWidget {
  const _RetryQuestions(this.items);
  final List<ResultQuestionReview> items;
  @override
  State<_RetryQuestions> createState() => _RetryQuestionsState();
}

class _RetryQuestionsState extends State<_RetryQuestions> {
  int index = 0, correct = 0;
  int? picked;
  @override
  Widget build(BuildContext context) {
    final q = widget.items[index];
    final last = index == widget.items.length - 1;
    final locale = Localizations.localeOf(context).languageCode;
    final text = locale == 'hi' ? q.textHi : locale == 'pa' ? q.textPa : null;
    final options = locale == 'hi' ? q.optionsHi : locale == 'pa' ? q.optionsPa : null;
    final note = locale == 'hi' ? q.explanationHi : locale == 'pa' ? q.explanationPa : null;
    return SafeArea(child: SingleChildScrollView(key: ValueKey(index),
      padding: const EdgeInsets.fromLTRB(20,0,20,20), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Mistake Bank · ${index+1} of ${widget.items.length}',style: studyTitle),
          const SizedBox(height: 14),
          Text(text ?? q.text,style: studyTitle.copyWith(fontSize: 16)),
          for (final (i,option) in (options != null && options.length == q.options.length ? options : q.options).indexed)
            ListTile(contentPadding: EdgeInsets.zero,title: Text(option),
              leading: Icon(picked != null && i == q.correct ? Icons.check_circle :
                picked == i ? Icons.cancel : Icons.circle_outlined,
                color: picked != null && i == q.correct ? Colors.teal : picked == i ? Colors.red : studyMuted),
              onTap: picked != null ? null : () => setState(() {picked = i; if (i == q.correct) correct++;})),
          if (picked != null) ...[
            Text(note ?? q.explanation),
            if (last) Text('$correct of ${widget.items.length} correct',style: studyTitle),
            FilledButton(onPressed: () {
              if (last) { Navigator.pop(context); } else { setState(() {index++;picked=null;}); }
            }, child: Text(last ? 'Done' : 'Next')),
          ],
        ])));
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});
  final Result result;
  @override
  Widget build(BuildContext context) {
    final review = result.questionReview.isNotEmpty;
    final mistakes = result.incorrectCount > 0 || result.skippedCount > 0;
    final percent = result.percentageScore;
    final title = result.testName.trim().isEmpty ? context.l10n.resultTestResult : result.testName;
    final band = percent >= 80 ? const Color(0xFF10B981) : percent >= 60 ? const Color(0xFFF59E0B) : Colors.blue;
    void analysis() => context.push('/result-summary',extra:result.attemptId);
    return Material(color: Colors.white,shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),side: const BorderSide(color: studyLine)),
      child: Padding(padding: const EdgeInsets.all(14),child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,children: [
        InkWell(key: const Key('results-open-summary'),onTap: analysis,child: Column(children: [
          Wrap(alignment: WrapAlignment.spaceBetween,spacing: 8,runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,children: [
              _Pill(result.category.isEmpty ? result.attemptType : result.category, const Color(0xFF92400E),const Color(0xFFFEF3C7)),
              Text(_formatDateCompact(context,result.calculatedAt),style: const TextStyle(fontSize:12,color:studyMuted)),
              if (result.rank != null) _Pill('Rank #${result.rank}',const Color(0xFF1D4ED8),const Color(0xFFEFF6FF)),
            ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(title,style: studyTitle.copyWith(fontSize:15))),
            const SizedBox(width: 10),
            SizedBox.square(dimension: 46,child: Stack(fit: StackFit.expand,children: [
              CircularProgressIndicator(value: (percent/100).clamp(0.0,1.0).toDouble(),
                color:band,strokeWidth:4,backgroundColor:studyLine),
              Center(child: FittedBox(child: Text('${percent.round()}%',style: studyTitle.copyWith(fontSize:12)))),
            ])),
          ]),
        ],crossAxisAlignment:CrossAxisAlignment.stretch)),
        const Divider(height:20,color:studyLine),
        Wrap(alignment: WrapAlignment.spaceBetween,crossAxisAlignment: WrapCrossAlignment.center,spacing:6,children: [
          Wrap(spacing:8,children: [
            for (final (icon,count,color,label) in [
              (Icons.check,result.correctCount,ResultPalette.correct,context.l10n.resultsCorrectCount(result.correctCount)),
              (Icons.close,result.incorrectCount,ResultPalette.wrong,context.l10n.resultsIncorrectCount(result.incorrectCount)),
              (Icons.remove,result.skippedCount,studyMuted,context.l10n.resultsSkippedCount(result.skippedCount)),
            ]) Semantics(label:label,excludeSemantics:true,child:Row(mainAxisSize:MainAxisSize.min,children:[
              Icon(icon,size:15,color:color),Text('$count',style:TextStyle(color:color,fontSize:12)),
            ])),
          ]),
          Wrap(crossAxisAlignment:WrapCrossAlignment.center,children: [
            IconButton(key: Key(review ? 'results-retake-secondary' : 'results-retake-primary'),
              tooltip: context.l10n.resultsRetake,onPressed: result.examId.trim().isEmpty ? null :
                () => context.push('/exam-details',extra:result.examId.trim()),icon:const Icon(Icons.replay,size:18)),
            OutlinedButton.icon(onPressed: analysis,iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward,size: 14,color: studyNavy),style: OutlinedButton.styleFrom(
              shape: const StadiumBorder(),minimumSize:const Size(82,34),
              padding: const EdgeInsets.symmetric(horizontal:10)),
              label: Text('Analysis',style:studyTitle.copyWith(fontSize:12))),
          ]),
        ]),
        if (review) TextButton(key: const Key('results-review-primary'),
          style: TextButton.styleFrom(foregroundColor: studyNavy,
            textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
          onPressed: () => context.push('/review',extra:result.attemptId),
          child: Text(mistakes ? context.l10n.resultsReviewMistakes : context.l10n.resultsReviewAnswers)),
      ])));
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FB),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              size: 30,
              color: const Color(0xFF0F2147),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.resultsEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.resultsEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onExplore,
            icon: const Icon(Icons.assignment_outlined),
            label: Text(context.l10n.resultsExploreTests),
          ),
        ],
      ),
    );
  }
}

class _FilteredResultsEmpty extends StatelessWidget {
  const _FilteredResultsEmpty({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 44),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.resultsNoMatchTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.resultsNoMatchBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(context.l10n.resultsResetFilters),
          ),
        ],
      ),
    );
  }
}

class _ResultsLoadingView extends StatelessWidget {
  const _ResultsLoadingView();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget block(double height) => Container(
          height: height,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
          ),
        );
    return SkeletonShimmer(
      child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        block(260),
        const SizedBox(height: AppSpacing.lg),
        block(56),
        const SizedBox(height: AppSpacing.xl),
        block(210),
        const SizedBox(height: AppSpacing.sm),
        block(210),
      ],
    ),
    );
  }
}

String _formatDateCompact(BuildContext context, DateTime value) {
  if (value.millisecondsSinceEpoch == 0) return context.l10n.dateUnavailable;
  return formatDayMonth(context, value.toLocal());
}

String _sortLabel(BuildContext context, ResultSortOption option) {
  final l10n = context.l10n;
  return switch (option) {
    ResultSortOption.newest => l10n.resultsSortNewest,
    ResultSortOption.highestScore => l10n.resultsSortHighestScore,
    ResultSortOption.highestAccuracy => l10n.resultsSortHighestAccuracy,
  };
}


class _SubjectScores extends StatefulWidget {
  const _SubjectScores(this.results);
  final List<Result> results;
  @override
  State<_SubjectScores> createState() => _SubjectScoresState();
}

class _SubjectScoresState extends State<_SubjectScores> {
  bool weakest = true;
  String? expanded;

  @override
  Widget build(BuildContext context) {
    final bySubject = <String,List<(Result,SectionSummary)>>{};
    for (final result in widget.results) {
      for (final section in AttemptResultSummary.fromResult(result,history: const []).sections) {
        if (section.name.trim().isNotEmpty && section.answered > 0) {
          (bySubject[section.name] ??= []).add((result,section));
        }
      }
    }
    if (bySubject.isEmpty) return const Text('No section scores available yet.');
    final scores = <String,double>{};
    for (final entry in bySubject.entries) {
      final correct = entry.value.fold<int>(0,(n,e) => n + e.$2.correct);
      final answered = entry.value.fold<int>(0,(n,e) => n + e.$2.answered);
      scores[entry.key] = correct / answered;
    }
    final names = scores.keys.toList()..sort((a,b) => scores[a]!.compareTo(scores[b]!));
    Widget highlight(String name,bool strong) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: strong ? const Color(0xFFECFDF5) : const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
        Text(strong ? 'STRONGEST' : 'NEEDS FOCUS',style: TextStyle(fontSize: 10,letterSpacing: .6,
          fontWeight: FontWeight.w700,color: strong ? const Color(0xFF047857) : const Color(0xFFBE123C))),
        const SizedBox(height: 8),
        Text('$name · ${(100*scores[name]!).round()}%',style: studyTitle.copyWith(fontSize: 16)),
      ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch,children: [
      if (scores[names.first] != scores[names.last])
        StudyPair(highlight(names.last,true),highlight(names.first,false)),
      const SizedBox(height: 10),
      Wrap(alignment: WrapAlignment.spaceBetween,crossAxisAlignment: WrapCrossAlignment.center,children: [
        Text('All subjects (${names.length})',style: studyTitle.copyWith(fontSize: 15)),
        TextButton.icon(onPressed: () => setState(() => weakest = !weakest),
          iconAlignment: IconAlignment.end,icon: const Icon(Icons.swap_vert,size: 16),
          label: Text(weakest ? 'Weakest first' : 'Strongest first')),
      ]),
      for (final name in weakest ? names : names.reversed)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.circular(16),
            border: Border.all(color: expanded == name ? studyNavy : studyLine)),
          child: Column(children: [
            ListTile(
              onTap: () => setState(() => expanded = expanded == name ? null : name),
              leading: const Icon(Icons.menu_book_outlined,color: studyNavy),
              title: Text('$name · ${(scores[name]!*100).round()}%',style: studyTitle.copyWith(fontSize:14)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(value:scores[name],minHeight:6,
                  borderRadius:BorderRadius.circular(5),backgroundColor:studyLine,
                  color:scores[name]! >= .75 ? Colors.teal : const Color(0xFFF59E0B))),
              trailing: Icon(expanded == name ? Icons.expand_less : Icons.expand_more),
            ),
            if (expanded == name)
              for (final (result,section) in bySubject[name]!)
                ListTile(dense:true,
                  title:Text(result.testName.isEmpty ? _formatDateCompact(context,result.calculatedAt) : result.testName),
                  subtitle: Text('${section.correct} correct · ${section.wrong} wrong · ${section.skipped} skipped'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/result-summary',extra:result.attemptId)),
          ])),
    ]);
  }
}
