import '../../../shared/widgets/study_ui.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// ignore_for_file: unused_element, unused_element_parameter, unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/analytics_model.dart';
import '../../../core/providers/mobile_analytics_provider.dart';
import '../../../core/models/exam_model.dart';
import '../../../core/models/result_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../companion/presentation/providers/daily_companion_providers.dart';
import '../../content_planning/presentation/mobile_content_planning_providers.dart';
import '../../content_planning/presentation/widgets/mobile_planned_content_section.dart';
import '../../exam_preferences/presentation/providers/exam_preferences_providers.dart';
import '../../exams/domain/exam_catalog.dart';
import '../../exams/presentation/providers/exam_catalog_providers.dart';
import '../../exams/presentation/providers/exam_providers.dart';
import '../../notifications/presentation/mobile_notifications_screen.dart';
import '../../profile/presentation/providers/analytics_providers.dart';
import '../../promotions/domain/promotion_campaign.dart';
import '../../promotions/presentation/providers/promotion_providers.dart';
import '../../promotions/presentation/widgets/promotion_carousel.dart';
import '../../results/presentation/providers/result_providers.dart';
import '../../learn/presentation/learn_subject_shelf.dart';
import '../domain/mobile_home_configuration.dart';
import 'home_exam_priority.dart';
import 'home_primary_action.dart';
import 'mobile_home_providers.dart';
import 'providers/official_exam_icons_provider.dart';
import 'official_exam_icons_embedded.dart';
import 'mobile_custom_home_section.dart';
import '../../../l10n/l10n.dart';
import '../../preferences/presentation/app_language_picker.dart';

final homeV8SelectedExamCodesProvider = Provider<AsyncValue<List<String>>>((
  ref,
) {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) return const AsyncValue.data(<String>[]);
  return ref.watch(selectedExamCodesProvider);
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.now});

  final DateTime Function()? now;

  Future<void> _refreshAll(WidgetRef ref) async {
    ref
      ..invalidate(userAnalyticsProvider)
      ..invalidate(inProgressExamsProvider)
      ..invalidate(availableExamsProvider)
      ..invalidate(userResultsProvider)
      ..invalidate(dailyCompanionSnapshotProvider)
      ..invalidate(homeV8SelectedExamCodesProvider)
      ..invalidate(examCatalogProvider)
      ..invalidate(mobileHomeConfigurationProvider)
      ..invalidate(promotionsForPlacementProvider(PromotionPlacement.home))
      ..invalidate(mobileContentPlanProvider('home_learn'))
      ..invalidate(mobileContentPlanProvider('home_current_affairs'))
      ..invalidate(mobileNotificationInboxProvider);

    Future<void> settle(Future<Object?> request) async {
      try {
        await request;
      } catch (_) {
        // Each Home module owns its own recovery state.
      }
    }

    await Future.wait([
      settle(ref.read(userAnalyticsProvider.future)),
      settle(ref.read(inProgressExamsProvider.future)),
      settle(ref.read(availableExamsProvider.future)),
      settle(ref.read(userResultsProvider.future)),
      settle(ref.read(dailyCompanionSnapshotProvider.future)),
      settle(ref.read(examCatalogProvider.future)),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeAsync = ref.watch(inProgressExamsProvider);
    final availableAsync = ref.watch(availableExamsProvider);
    final resultsAsync = ref.watch(userResultsProvider);
    final companionAsync = ref.watch(dailyCompanionSnapshotProvider);
    final selectedCodesAsync = ref.watch(homeV8SelectedExamCodesProvider);
    final campaignsAsync = ref.watch(
      promotionsForPlacementProvider(PromotionPlacement.home),
    );
    final homeConfigAsync = ref.watch(mobileHomeConfigurationProvider);
    final canonicalCatalogAsync = ref.watch(examCatalogProvider);
    final officialExamIconUrls =
        ref.watch(officialExamIconUrlsProvider).value ??
        const <String, String>{};
    final user = ref.watch(authStateChangesProvider).value;
    final notificationUnreadCount = user == null
        ? 0
        : (ref
                  .watch(mobileNotificationInboxProvider)
                  .value
                  ?.where((item) => item.isUnread)
                  .length ??
              0);
    final currentTime = now?.call() ?? DateTime.now();
    final mobileAnalytics = ref.read(mobileAnalyticsClientProvider);
    final promotionExposureStore = ref.read(promotionExposureStoreProvider);
    unawaited(
      mobileAnalytics.trackOnce(
        'home_view',
        'home_view',
        metadata: const <String, Object?>{'screen': 'home'},
      ),
    );

    final active = activeAsync.value ?? const <Exam>[];
    final available = availableAsync.value ?? const <Exam>[];
    final results = resultsAsync.value ?? const <Result>[];
    final selectedCodes = selectedCodesAsync.value ?? const <String>[];
    final prioritizedAvailable = prioritizeHomeExams(
      exams: available,
      selectedExamCodes: selectedCodes,
    );
    final snapshot = companionAsync.value;
    final dueCount = snapshot?.dueItems(currentTime).length ?? 0;
    final actionState = _resolveActionState(
      activeAsync: activeAsync,
      resultsAsync: resultsAsync,
      availableAsync: availableAsync,
      companionLoading: companionAsync.isLoading && snapshot == null,
      dueRevisionCount: dueCount,
      now: currentTime,
      activeTests: active,
      results: results,
      availableTests: prioritizedAvailable,
    );
    final campaigns = campaignsAsync.value ?? const <PromotionCampaign>[];
    final homeConfig =
        homeConfigAsync.value ?? MobileHomeConfiguration.fallback;
    final canonicalCatalog = canonicalCatalogAsync.value;
    final homeExamFamilies = _resolveCanonicalHomeFamilies(
      configuration: homeConfig,
      catalog: canonicalCatalog,
    );
    final homeFeaturedSeries = _resolveCanonicalHomeSeries(
      configuration: homeConfig,
      catalog: canonicalCatalog,
    );
    final examCategoriesSetting = homeConfig.settingFor('exam_categories');
    final featuredSeriesSetting = homeConfig.settingFor('featured_test_series');
    final continueLearningSetting = homeConfig.settingFor('continue_learning');
    final recommendedLearningSetting = homeConfig.settingFor(
      'recommended_learning',
    );
    final currentAffairsSetting = homeConfig.settingFor('current_affairs');
    final todayGoalSetting = homeConfig.settingFor('today_goal');
    final activityTitle = todayGoalSetting.title.trim();
    final legacyActivityTitle =
        activityTitle.replaceAll('’', "'").toLowerCase() == "today's goal";
    final heroSetting = homeConfig.settingFor('hero');

    final configurableSections = <String, Widget>{
      'hero': heroSetting.isVisible
          ? Column(
              children: [
                StudyPair(
                  LearnResumeCard(compact: true, fallback: StudyAction(
                    active.isEmpty ? context.l10n.homeLearn : active.first.title,
                    active.isEmpty ? context.l10n.homeExplore : context.l10n.homeTests,
                    Icons.play_circle_outline_rounded,
                    () {
                      if (active.isEmpty) {
                        context.go('/learn');
                      } else {
                        context.push('/test-attempt', extra: active.first.id);
                      }
                    },
                    dark: true,
                  )),
                  _DailyRing(count: snapshot?.completedToday,
                    target: snapshot?.settings.dailyQuestionGoal),
                  ratio: 2,
                ),
                const SizedBox(height: 12),
                _QuickActions(
                  onTests: () => context.go('/exams'),
                  onQuiz: () => context.go('/current-affairs?tab=quiz'),
                  onPapers: () => context.go('/exams?q=PYQ'),
                  onBookmarks: () => context.push('/profile-bookmarks'),
                ),
                const SizedBox(height: 16),
                if (homeConfig.heroSlides.isNotEmpty)
                  _ConfiguredHeroCarousel(
                    slides: homeConfig.heroSlides,
                    onImpression: (slide) => unawaited(
                      mobileAnalytics.track(
                        'hero_impression',
                        entityType: 'hero_slide',
                        entityId: slide.id,
                        placement: 'home',
                      ),
                    ),
                    onClick: (slide) => unawaited(
                      mobileAnalytics.track(
                        'hero_click',
                        entityType: 'hero_slide',
                        entityId: slide.id,
                        placement: 'home',
                      ),
                    ),
                  ),
                if (campaigns.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  PromotionCarousel(
                    campaigns: campaigns,
                    compact: true,
                    onImpression: (campaign) {
                      unawaited(
                        promotionExposureStore.recordImpression(campaign),
                      );
                      unawaited(
                        mobileAnalytics.track(
                          'promotion_impression',
                          entityType: 'promotion',
                          entityId: campaign.id,
                          placement: 'home',
                        ),
                      );
                    },
                    onAction: (campaign) => unawaited(
                      mobileAnalytics.track(
                        'promotion_click',
                        entityType: 'promotion',
                        entityId: campaign.id,
                        placement: 'home',
                      ),
                    ),
                    onDismiss: (campaign) {
                      unawaited(promotionExposureStore.dismiss(campaign.id));
                      unawaited(
                        mobileAnalytics.track(
                          'promotion_dismiss',
                          entityType: 'promotion',
                          entityId: campaign.id,
                          placement: 'home',
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 12),
              ],
            )
          : const SizedBox.shrink(),
      'exam_categories': examCategoriesSetting.isVisible
          ? Column(
              children: [
                _SectionTitle(
                  title: examCategoriesSetting.title.trim().isNotEmpty
                      ? examCategoriesSetting.title
                      : context.l10n.homeExamCategories,
                  action: context.l10n.homeSeeAll,
                  onAction: () => context.go('/exams'),
                  subtitle: examCategoriesSetting.subtitle,
                  iconName: examCategoriesSetting.iconName,
                  iconUrl: examCategoriesSetting.iconUrl,
                ),
                const SizedBox(height: 3),
                canonicalCatalogAsync.when(
                  loading: () => homeExamFamilies.isEmpty
                      ? const _LoadingCard(height: 196)
                      : _ExamCategoriesGrid(
                          families: homeExamFamilies,
                          overrides: homeConfig.itemOverrides,
                          officialIconUrls: officialExamIconUrls,
                          layout: examCategoriesSetting.layout,
                          columns: examCategoriesSetting.columns,
                          onOpen: (family) => context.push(
                            '/exam-category?family=' +
                                Uri.encodeQueryComponent(family),
                          ),
                        ),
                  error: (error, stack) => homeExamFamilies.isEmpty
                      ? _ErrorCard(
                          title: context.l10n.homeCategoriesFailed,
                          onRetry: () => ref.invalidate(examCatalogProvider),
                        )
                      : _ExamCategoriesGrid(
                          families: homeExamFamilies,
                          overrides: homeConfig.itemOverrides,
                          officialIconUrls: officialExamIconUrls,
                          layout: examCategoriesSetting.layout,
                          columns: examCategoriesSetting.columns,
                          onOpen: (family) => context.push(
                            '/exam-category?family=' +
                                Uri.encodeQueryComponent(family),
                          ),
                        ),
                  data: (_) => homeExamFamilies.isEmpty
                      ? _EmptyRecommendations(
                          catalogueEmpty: true,
                          emptyText: context.l10n.homeNoCategories,
                          onBrowse: () => context.go('/exams'),
                        )
                      : _ExamCategoriesGrid(
                          families: homeExamFamilies,
                          overrides: homeConfig.itemOverrides,
                          officialIconUrls: officialExamIconUrls,
                          layout: examCategoriesSetting.layout,
                          columns: examCategoriesSetting.columns,
                          onOpen: (family) => context.push(
                            '/exam-category?family=' +
                                Uri.encodeQueryComponent(family),
                          ),
                        ),
                ),
                const SizedBox(height: 8),
              ],
            )
          : const SizedBox.shrink(),
      'featured_test_series': featuredSeriesSetting.isVisible
          ? Column(
              children: [
                _SectionTitle(
                  title: featuredSeriesSetting.title.trim().isNotEmpty
                      ? featuredSeriesSetting.title
                      : context.l10n.homeFeaturedSeries,
                  action: context.l10n.homeSeeAll,
                  onAction: () => context.go('/exams'),
                  subtitle: featuredSeriesSetting.subtitle,
                  iconName: featuredSeriesSetting.iconName,
                  iconUrl: featuredSeriesSetting.iconUrl,
                ),
                const SizedBox(height: 6),
                canonicalCatalogAsync.when(
                  loading: () => homeFeaturedSeries.isEmpty
                      ? const _LoadingCard(height: 194)
                      : _ConfiguredSeriesRail(
                          series: homeFeaturedSeries,
                          overrides: homeConfig.itemOverrides,
                          layout: featuredSeriesSetting.layout,
                          columns: featuredSeriesSetting.columns,
                          onOpen: (series) => context.push(
                            '/test-series?id=' +
                                Uri.encodeQueryComponent(series.id),
                          ),
                        ),
                  error: (error, stack) => homeFeaturedSeries.isEmpty
                      ? _ErrorCard(
                          title: context.l10n.homeSeriesFailed,
                          onRetry: () => ref.invalidate(examCatalogProvider),
                        )
                      : _ConfiguredSeriesRail(
                          series: homeFeaturedSeries,
                          overrides: homeConfig.itemOverrides,
                          layout: featuredSeriesSetting.layout,
                          columns: featuredSeriesSetting.columns,
                          onOpen: (series) => context.push(
                            '/test-series?id=' +
                                Uri.encodeQueryComponent(series.id),
                          ),
                        ),
                  data: (_) => homeFeaturedSeries.isEmpty
                      ? _EmptyRecommendations(
                          catalogueEmpty: true,
                          onBrowse: () => context.go('/exams'),
                        )
                      : _ConfiguredSeriesRail(
                          series: homeFeaturedSeries,
                          overrides: homeConfig.itemOverrides,
                          layout: featuredSeriesSetting.layout,
                          columns: featuredSeriesSetting.columns,
                          onOpen: (series) => context.push(
                            '/test-series?id=' +
                                Uri.encodeQueryComponent(series.id),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
              ],
            )
          : const SizedBox.shrink(),
      'continue_learning': continueLearningSetting.isVisible
          ? Column(
              children: [
                _SectionTitle(
                  title: continueLearningSetting.title.trim().isNotEmpty
                      ? continueLearningSetting.title
                      : context.l10n.homeContinueLearning,
                  action: context.l10n.homeSeeAll,
                  onAction: () => context.go('/learn'),
                  subtitle: continueLearningSetting.subtitle,
                  iconName: continueLearningSetting.iconName,
                  iconUrl: continueLearningSetting.iconUrl,
                ),
                const SizedBox(height: 6),
                _ContinueLearningCard(
                  key: const Key('home-primary-action'),
                  state: actionState,
                  onOpen: (action) => _openAction(context, action),
                  onRetry: () {
                    ref
                      ..invalidate(inProgressExamsProvider)
                      ..invalidate(userResultsProvider)
                      ..invalidate(availableExamsProvider)
                      ..invalidate(dailyCompanionSnapshotProvider);
                  },
                ),
                const SizedBox(height: 16),
              ],
            )
          : const SizedBox.shrink(),
      'recommended_learning': recommendedLearningSetting.isVisible
          ? MobilePlannedContentSection(
              slotKey: 'home_learn',
              compactRows: true,
              title: recommendedLearningSetting.title.trim().isNotEmpty
                  ? recommendedLearningSetting.title
                  : context.l10n.homeRecommendedLearning,
              subtitle: recommendedLearningSetting.subtitle,
              iconName: recommendedLearningSetting.iconName,
              iconUrl: recommendedLearningSetting.iconUrl,
            )
          : const SizedBox.shrink(),
      'current_affairs': currentAffairsSetting.isVisible
          ? MobilePlannedContentSection(
              slotKey: 'home_current_affairs',
              title: currentAffairsSetting.title.trim().isNotEmpty
                  ? currentAffairsSetting.title
                  : context.l10n.homeCurrentAffairs,
              subtitle: currentAffairsSetting.subtitle,
              iconName: currentAffairsSetting.iconName,
              iconUrl: currentAffairsSetting.iconUrl,
            )
          : const SizedBox.shrink(),
      'today_goal': todayGoalSetting.isVisible
          ? Column(
              children: [
                _SectionTitle(
                  title: activityTitle.isEmpty || legacyActivityTitle
                      ? context.l10n.homeTodayActivity
                      : activityTitle,
                  subtitle: todayGoalSetting.subtitle,
                  iconName: todayGoalSetting.iconName,
                  iconUrl: todayGoalSetting.iconUrl,
                ),
                const SizedBox(height: 6),
                if (snapshot != null) ...[
                  Material(color: Colors.white, borderRadius: BorderRadius.circular(16),
                    child: Column(children: [
                      for (final (title, done, route) in [
                        (context.l10n.homeRevision, snapshot.remainingGoal(currentTime) == 0, '/daily'),
                        (context.l10n.homeTests, results.any((r) =>
                          DateUtils.isSameDay(currentTime.toLocal(), r.calculatedAt.toLocal())), '/exams'),
                      ])
                        ListTile(
                          leading: Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined,
                            color: done ? const Color(0xFF047857) : studyMuted),
                          title: Text(title, style: studyTitle.copyWith(fontSize: 14)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () { if (route == '/daily') { context.push(route); } else { context.go(route); } },
                        ),
                    ])),
                  const SizedBox(height: 8),
                ],
                resultsAsync.when(
                  loading: () => const _LoadingCard(height: 112),
                  error: (error, stack) => user == null
                      ? _TodayActivityCard(
                          results: const [],
                          now: currentTime,
                          onTap: () => context.go('/results'),
                        )
                      : _ErrorCard(
                          title: context.l10n.homeProgressUnavailable,
                          onRetry: () => ref.invalidate(userResultsProvider),
                        ),
                  data: (results) => _TodayActivityCard(
                    results: results,
                    now: currentTime,
                    onTap: () => context.go('/results'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            )
          : const SizedBox.shrink(),
      for (final section in homeConfig.customSections)
        section.id: MobileCustomHomeSectionView(section: section),
    };

    final orderedSections = homeConfig.sectionOrder
        .map((key) => configurableSections[key])
        .whereType<Widget>()
        .toList(growable: false);

    return ColoredBox(
      color: const Color(0xFFF8F9FA),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refreshAll(ref),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, AppSpacing.sm, 16, 112),
                sliver: SliverList.list(
                  children: [
                    _HomeHeader(
                      name:
                          _displayName(user?.displayName, user?.email) ??
                          context.l10n.homeStudent,
                      greeting: _greeting(context, currentTime),
                      dateLabel: formatWeekdayDayMonth(context, currentTime),
                      photoUrl: user?.photoURL,
                      onSearch: () => context.go('/exams'),
                      onNotifications: () => context.push('/notifications'),
                      notificationUnreadCount: notificationUnreadCount,
                      onProfile: () => context.push('/profile'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('${_greeting(context, currentTime)}, ${_displayName(user?.displayName, user?.email) ?? context.l10n.homeStudent}',
                      style: studyTitle.copyWith(fontSize: 21)),
                    const SizedBox(height: 14),
                    ...orderedSections,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _homeFamilyLabel(BuildContext context, MobileFeaturedExamFamily family) {
  final l10n = context.l10n;
  final key = (family.code + ' ' + family.name).toLowerCase();
  if (key.contains('punjab')) return l10n.familyPunjab;
  if (key.contains('ssc') || key.contains('staff selection')) return 'SSC';
  if (key.contains('bank')) return l10n.familyBanking;
  if (key.contains('rail')) return l10n.familyRailway;
  if (key.contains('teach')) return l10n.familyTeaching;
  if (key.contains('defen') || key.contains('army') || key.contains('navy')) {
    return l10n.familyDefence;
  }
  if (key.contains('pcs') || key.contains('state civil'))
    return l10n.familyStatePcs;
  if (key.contains('other')) return l10n.familyOther;
  return family.name;
}

int _homeFamilyPriority(MobileFeaturedExamFamily family) {
  final key = (family.code + ' ' + family.name).toLowerCase();
  if (key.contains('punjab')) return 0;
  if (key.contains('ssc') || key.contains('staff selection')) return 1;
  if (key.contains('bank')) return 2;
  if (key.contains('rail')) return 3;
  if (key.contains('teach')) return 4;
  if (key.contains('defen') || key.contains('army') || key.contains('navy')) {
    return 5;
  }
  if (key.contains('pcs') || key.contains('state civil')) return 6;
  if (key.contains('other')) return 7;
  return 50;
}

List<MobileFeaturedExamFamily> _resolveCanonicalHomeFamilies({
  required MobileHomeConfiguration configuration,
  required ExamCatalogSnapshot? catalog,
}) {
  if (catalog == null) return const <MobileFeaturedExamFamily>[];

  final byCode = <String, ExamCatalogCategory>{
    for (final category in catalog.categories)
      category.code.trim().toLowerCase(): category,
  };
  final resolved = <MobileFeaturedExamFamily>[];
  final seen = <String>{};

  void addCategory(ExamCatalogCategory category, {String? configuredId}) {
    final code = category.code.trim();
    final normalized = code.toLowerCase();
    if (normalized.isEmpty || !seen.add(normalized)) return;
    resolved.add(
      MobileFeaturedExamFamily(
        id: configuredId?.trim().isNotEmpty == true
            ? configuredId!.trim()
            : code,
        code: code,
        name: category.name,
        iconUrl: category.iconUrl,
        colorHex: category.colorHex,
      ),
    );
  }

  for (final configured in configuration.featuredExamFamilies) {
    final category = byCode[configured.code.trim().toLowerCase()];
    if (category != null) {
      addCategory(category, configuredId: configured.id);
    }
  }

  for (final category in catalog.categories) {
    addCategory(category);
  }

  resolved.sort((left, right) {
    final priority = _homeFamilyPriority(
      left,
    ).compareTo(_homeFamilyPriority(right));
    if (priority != 0) return priority;
    return left.name.toLowerCase().compareTo(right.name.toLowerCase());
  });

  return resolved.take(8).toList(growable: false);
}

List<MobileFeaturedTestSeries> _resolveCanonicalHomeSeries({
  required MobileHomeConfiguration configuration,
  required ExamCatalogSnapshot? catalog,
}) {
  if (catalog == null) return const <MobileFeaturedTestSeries>[];

  final byId = <String, ExamSeriesSummary>{
    for (final series in catalog.series) series.id: series,
  };
  final configuredIds = configuration.featuredTestSeriesIds
      .map((id) => id.trim())
      .where((id) => id.isNotEmpty)
      .toList(growable: false);

  final resolvedConfigured = configuredIds
      .map((id) => byId[id])
      .whereType<ExamSeriesSummary>()
      .toList(growable: false);

  final source = resolvedConfigured.isNotEmpty
      ? resolvedConfigured
      : catalog.series.take(8).toList(growable: false);

  return source
      .map(
        (series) => MobileFeaturedTestSeries(
          id: series.id,
          code: series.code,
          name: series.name,
          examName: series.examName,
          testCount: series.comingSoon
              ? series.testCount
              : series.liveTestCount,
          questionCount: series.questionCount,
          durationSeconds: series.durationSeconds,
          totalMarks: series.totalMarks,
        ),
      )
      .toList(growable: false);
}

class _ConfiguredHeroCarousel extends StatefulWidget {
  const _ConfiguredHeroCarousel({
    required this.slides,
    this.onImpression,
    this.onClick,
  });

  final List<MobileHeroSlide> slides;
  final ValueChanged<MobileHeroSlide>? onImpression;
  final ValueChanged<MobileHeroSlide>? onClick;

  @override
  State<_ConfiguredHeroCarousel> createState() =>
      _ConfiguredHeroCarouselState();
}

class _ConfiguredHeroCarouselState extends State<_ConfiguredHeroCarousel> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.slides.isEmpty) return;
      widget.onImpression?.call(widget.slides.first);
    });
  }

  Future<void> _open(MobileHeroSlide slide) async {
    if (!mounted) return;
    widget.onClick?.call(slide);
    switch (slide.destinationType) {
      case 'exam':
        if (slide.destinationValue.isNotEmpty) {
          context.push('/exam-details', extra: slide.destinationValue);
        } else {
          context.go('/exams');
        }
        return;
      case 'test_series':
        final destination = slide.destinationValue.trim();
        if (destination.isNotEmpty) {
          context.push(
            '/test-series?id=${Uri.encodeQueryComponent(destination)}',
          );
        } else {
          context.go('/exams');
        }
        return;
      case 'learn':
        final destination = slide.destinationValue.trim();
        context.go(destination.startsWith('/') ? destination : '/learn');
        return;
      case 'page':
        final destination = slide.destinationValue.trim();
        if (destination.isNotEmpty) {
          context.push('/page/${Uri.encodeComponent(destination)}');
        }
        return;
      case 'url':
        final uri = Uri.tryParse(slide.destinationValue);
        if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return;
      default:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height = textScale > 1.3
        ? (246 * textScale).clamp(320, 500).toDouble()
        : 218.0;

    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            itemCount: slides.length,
            onPageChanged: (value) {
              setState(() => _index = value);
              if (value >= 0 && value < slides.length) {
                widget.onImpression?.call(slides[value]);
              }
            },
            itemBuilder: (context, index) {
              final slide = slides[index];
              final hasImage = slide.imageUrl.trim().isNotEmpty;
              final hasAction =
                  slide.destinationType != 'none' &&
                  (slide.destinationType != 'url' ||
                      slide.destinationValue.trim().isNotEmpty);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: hasAction ? () => _open(slide) : null,
                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFE7EFE7),
                            Color(0xFFF8F9FA),
                            Color(0xFFE1EBE2),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (hasImage)
                            Image.network(
                              slide.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(
                                    0xFFF8F9FA,
                                  ).withValues(alpha: .98),
                                  const Color(
                                    0xFFF8F9FA,
                                  ).withValues(alpha: .86),
                                  const Color(
                                    0xFFF8F9FA,
                                  ).withValues(alpha: .18),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  slide.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      AppTypography.premiumHeading(
                                        Theme.of(
                                          context,
                                        ).textTheme.headlineSmall,
                                      ).copyWith(
                                        color: const Color(0xFF0C131F),
                                        height: 1.04,
                                      ),
                                ),
                                if (slide.subtitle.trim().isNotEmpty) ...[
                                  const SizedBox(height: 7),
                                  SizedBox(
                                    width:
                                        MediaQuery.sizeOf(context).width * .62,
                                    child: Text(
                                      slide.subtitle,
                                      maxLines: textScale > 1.3 ? 3 : 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: const Color(0xFF58646F),
                                            height: 1.3,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                if (hasAction)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF15806C),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      slide.ctaLabel.trim().isEmpty
                                          ? context.l10n.homeExplore
                                          : slide.ctaLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                  ),
                              ],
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
        ),
        if (slides.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              slides.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: index == _index ? 9 : 7,
                height: index == _index ? 9 : 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: index == _index
                      ? const Color(0xFF15806C)
                      : const Color(0xFFD9E1EA),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ConfiguredSeriesRail extends StatefulWidget {
  const _ConfiguredSeriesRail({
    required this.series,
    required this.onOpen,
    this.overrides = const {},
    this.officialIconUrls = const {},
    this.layout = '',
    this.columns = 0,
  });

  final List<MobileFeaturedTestSeries> series;
  final ValueChanged<MobileFeaturedTestSeries> onOpen;
  final Map<String, MobileHomeItemOverride> overrides;
  final Map<String, String> officialIconUrls;
  final String layout;
  final int columns;

  @override
  State<_ConfiguredSeriesRail> createState() => _SeriesRailState();
}

class _SeriesRailState extends State<_ConfiguredSeriesRail> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final overrides = widget.overrides;
    final series = widget.series.where((s) => !(overrides[s.id]?.hidden ?? false)).toList();
    if (series.isEmpty) return const SizedBox.shrink();
    final exams = series.map((s) => s.examName.trim()).where((name) => name.isNotEmpty).toSet().toList();
    final active = exams.contains(selected) ? selected : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (exams.length > 1) ...[
        StudyTabs(['All', ...exams], active == null ? 0 : exams.indexOf(active) + 1,
          (i) => setState(() => selected = i == 0 ? null : exams[i - 1])),
        const SizedBox(height: 8),
      ],
      _cards(active == null ? series : series.where((s) => s.examName.trim() == active).toList()),
    ]);
  }

  Widget _cards(List<MobileFeaturedTestSeries> visibleSeries) {
    final overrides = widget.overrides;
    final onOpen = widget.onOpen;
    final layout = widget.layout;
    final columns = widget.columns;
    Widget card(int index, {bool compact = false, bool listMode = false}) {
      final item = visibleSeries[index];
      return _ConfiguredSeriesCard(
        item: item,
        itemOverride: overrides[item.id],
        alternate: index.isOdd,
        compact: compact,
        listMode: listMode,
        onTap: () => onOpen(item),
      );
    }

    switch (layout.trim().toLowerCase()) {
      case 'grid':
        final requestedColumns = columns <= 0 ? 2 : columns.clamp(1, 2).toInt();
        return LayoutBuilder(
          builder: (context, constraints) {
            final effectiveColumns = constraints.maxWidth < 330
                ? 1
                : requestedColumns;
            const gap = 8.0;
            final width =
                (constraints.maxWidth - gap * (effectiveColumns - 1)) /
                effectiveColumns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var index = 0; index < visibleSeries.length; index++)
                  SizedBox(
                    width: width,
                    height: effectiveColumns >= 2 ? 150 : 158,
                    child: card(index, compact: effectiveColumns >= 2),
                  ),
              ],
            );
          },
        );
      case 'list':
        return Column(
          children: [
            for (var index = 0; index < visibleSeries.length; index++) ...[
              SizedBox(height: 112, child: card(index, listMode: true)),
              if (index != visibleSeries.length - 1) const SizedBox(height: 8),
            ],
          ],
        );
      default:
        return LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = ((constraints.maxWidth - 8) / 2).clamp(
              166.0,
              220.0,
            );
            return SizedBox(
              height: 166,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: visibleSeries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) => SizedBox(
                  width: cardWidth,
                  child: card(index, compact: true),
                ),
              ),
            );
          },
        );
    }
  }
}

class _ConfiguredSeriesCard extends StatelessWidget {
  const _ConfiguredSeriesCard({
    required this.item,
    required this.alternate,
    required this.onTap,
    this.itemOverride,
    this.compact = false,
    this.listMode = false,
  });

  final MobileFeaturedTestSeries item;
  final MobileHomeItemOverride? itemOverride;
  final bool alternate;
  final VoidCallback onTap;
  final bool compact;
  final bool listMode;

  @override
  Widget build(BuildContext context) {
    if (itemOverride == null && !compact && !listMode) {
      return _DefaultCanonicalSeriesCard(
        item: item,
        alternate: alternate,
        onTap: onTap,
      );
    }

    final theme = Theme.of(context);
    final displayName = itemOverride?.title.trim().isNotEmpty == true
        ? itemOverride!.title
        : item.name;
    final displaySubtitle = itemOverride?.subtitle.trim().isNotEmpty == true
        ? itemOverride!.subtitle
        : item.examName;
    final badge = itemOverride?.badge.trim().isNotEmpty == true
        ? itemOverride!.badge
        : 'TEST SERIES';
    final imageUrl = itemOverride?.imageUrl.trim() ?? '';
    final hasImage = imageUrl.isNotEmpty;
    final foreground = compact
        ? const Color(0xFF0C131F)
        : hasImage || !alternate
        ? Colors.white
        : const Color(0xFF152746);
    final decoration = compact
        ? BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE8EBEE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x090C131F),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          )
        : BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: hasImage
                ? null
                : LinearGradient(
                    colors: alternate
                        ? const [Color(0xFFFFF0C6), Color(0xFFFFF9E8)]
                        : const [Color(0xFF04366B), Color(0xFF075A98)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            color: hasImage ? const Color(0xFF04366B) : null,
            border: Border.all(
              color: alternate && !hasImage
                  ? const Color(0xFFE7C879).withValues(alpha: .42)
                  : Colors.white.withValues(alpha: .08),
            ),
          );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          badge.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: compact
                ? const Color(0xFF15806C)
                : foreground.withValues(alpha: .78),
            fontWeight: FontWeight.w900,
            letterSpacing: .6,
            fontSize: compact ? 8 : null,
          ),
        ),
        SizedBox(height: compact ? 5 : 8),
        Row(
          children: [
            if (itemOverride?.iconUrl.trim().isNotEmpty == true) ...[
              Image.network(
                itemOverride!.iconUrl,
                width: compact ? 20 : 24,
                height: compact ? 20 : 24,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  _homeIconFromName(itemOverride!.iconName),
                  size: compact ? 20 : 24,
                  color: foreground,
                ),
              ),
              const SizedBox(width: 7),
            ] else if (itemOverride?.iconName.trim().isNotEmpty == true) ...[
              Icon(
                _homeIconFromName(itemOverride!.iconName),
                size: compact ? 20 : 24,
                color: foreground,
              ),
              const SizedBox(width: 7),
            ],
            Expanded(
              child: Text(
                displayName,
                maxLines: compact ? 2 : 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.premiumHeading(
                  compact
                      ? theme.textTheme.titleSmall
                      : theme.textTheme.titleLarge,
                ).copyWith(color: foreground, height: 1.06),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (!compact)
          Text(
            displaySubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: foreground.withValues(alpha: .72),
              fontWeight: FontWeight.w600,
            ),
          ),
        const Spacer(),
        if (compact)
          Row(
            children: [
              Expanded(
                child: _CompactSeriesMetric(
                  icon: Icons.description_outlined,
                  value: item.testCount > 0 ? item.testCount.toString() : '—',
                  label: context.l10n.homeTests,
                  foreground: foreground,
                ),
              ),
              Expanded(
                child: _CompactSeriesMetric(
                  icon: Icons.schedule_rounded,
                  value: item.durationSeconds > 0
                      ? (item.durationSeconds / 60).round().toString()
                      : '—',
                  label: context.l10n.homeMins,
                  foreground: foreground,
                ),
              ),
              Expanded(
                child: _CompactSeriesMetric(
                  icon: Icons.emoji_events_outlined,
                  value: item.totalMarks > 0
                      ? _formatSeriesMarks(item.totalMarks)
                      : '—',
                  label: context.l10n.homeMarks,
                  foreground: foreground,
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _SeriesMetric(
                  icon: Icons.quiz_outlined,
                  value: '${item.questionCount}',
                  label: context.l10n.homeQuestions,
                  light: alternate && !hasImage,
                ),
              ),
              Expanded(
                child: _SeriesMetric(
                  icon: Icons.schedule_rounded,
                  value: context.l10n.minutesShort(
                    (item.durationSeconds / 60).round(),
                  ),
                  label: context.l10n.homeDuration,
                  light: alternate && !hasImage,
                ),
              ),
              Expanded(
                child: _SeriesMetric(
                  icon: Icons.emoji_events_outlined,
                  value: _formatSeriesMarks(item.totalMarks),
                  label: context.l10n.homeMarks,
                  light: alternate && !hasImage,
                ),
              ),
              CircleAvatar(
                radius: 19,
                backgroundColor: alternate && !hasImage
                    ? const Color(0xFF0F2147)
                    : Colors.white.withValues(alpha: 0.16),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ],
          ),
      ],
    );

    return Material(
      color: Colors.transparent,
      borderRadius: decoration.borderRadius as BorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: decoration,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImage && !compact)
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              if (hasImage && !compact)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xE6032345), Color(0xB3054C80)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(compact ? 11 : 16),
                child: listMode ? Row(children: [Expanded(child: copy)]) : copy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactSeriesMetric extends StatelessWidget {
  const _CompactSeriesMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.foreground,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 14, color: foreground.withValues(alpha: .9)),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: foreground,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: foreground.withValues(alpha: .7),
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DefaultCanonicalSeriesCard extends StatelessWidget {
  const _DefaultCanonicalSeriesCard({
    required this.item,
    required this.alternate,
    required this.onTap,
  });

  final MobileFeaturedTestSeries item;
  final bool alternate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final durationMinutes = (item.durationSeconds / 60).round();
    final marks = _formatSeriesMarks(item.totalMarks);
    final foreground = alternate ? const Color(0xFF152746) : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: alternate
                  ? const [Color(0xFFFFF0C6), Color(0xFFFFF9E8)]
                  : const [Color(0xFF04366B), Color(0xFF075A98)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: alternate
                  ? const Color(0xFFE7C879).withValues(alpha: .42)
                  : Colors.white.withValues(alpha: .08),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F2745).withValues(alpha: 0.13),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -6,
                top: 23,
                child: Icon(
                  _seriesArtworkIconFromText(item.name + ' ' + item.examName),
                  size: 96,
                  color: alternate
                      ? const Color(0xFFB48220).withValues(alpha: .12)
                      : Colors.white.withValues(alpha: .10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 16, 15, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: alternate
                              ? const Color(0xFF8C6A2A).withValues(alpha: .50)
                              : Colors.white.withValues(alpha: .45),
                        ),
                      ),
                      child: Text(
                        'TEST SERIES',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: alternate
                              ? const Color(0xFF72531B)
                              : Colors.white.withValues(alpha: .88),
                          fontWeight: FontWeight.w900,
                          letterSpacing: .7,
                          fontSize: 9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 208,
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.premiumHeading(
                          theme.textTheme.titleLarge,
                        ).copyWith(color: foreground, height: 1.06),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.examName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground.withValues(alpha: .74),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.quiz_outlined,
                            value: item.questionCount.toString(),
                            label: context.l10n.homeQuestions,
                            light: alternate,
                          ),
                        ),
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.schedule_rounded,
                            value: context.l10n.minutesShort(durationMinutes),
                            label: context.l10n.homeDuration,
                            light: alternate,
                          ),
                        ),
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.emoji_events_outlined,
                            value: marks,
                            label: context.l10n.homeMarks,
                            light: alternate,
                          ),
                        ),
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: alternate
                              ? const Color(0xFF0F2147)
                              : Colors.white.withValues(alpha: 0.16),
                          child: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _seriesArtworkIconFromText(String value) {
  final haystack = value.toLowerCase();
  if (haystack.contains('police') || haystack.contains('defence')) {
    return Icons.shield_rounded;
  }
  if (haystack.contains('bank')) return Icons.account_balance_rounded;
  if (haystack.contains('rail')) return Icons.train_rounded;
  if (haystack.contains('teacher') || haystack.contains('teaching')) {
    return Icons.school_rounded;
  }
  return Icons.workspace_premium_rounded;
}

String _formatSeriesMarks(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(1);
}

class _HomePromoFallback extends StatelessWidget {
  const _HomePromoFallback();

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final largeText = scale > 1.3;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.35,
      child: Container(
        height: largeText ? 218 : 164,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFFE7EFE7), Color(0xFFF8F9FA), Color(0xFFE1EBE2)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(color: const Color(0xFFE3E8E4)),
        ),
        child: Stack(
          children: [
            const Positioned(
              right: -5,
              top: 0,
              bottom: 0,
              width: 166,
              child: _HomeEducationArt(),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 16, largeText ? 122 : 145, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        size: 18,
                        color: Color(0xFF15806C),
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'EXAMTREE',
                          style: TextStyle(
                            color: Color(0xFF15806C),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .9,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    context.l10n.homeHeroTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTypography.premiumHeading(
                          Theme.of(context).textTheme.headlineSmall,
                        ).copyWith(
                          color: const Color(0xFF0C131F),
                          fontSize: largeText ? 24 : 27,
                          height: 1.0,
                          letterSpacing: -.55,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    context.l10n.homeHeroBody,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF58646F),
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeEducationArt extends StatelessWidget {
  const _HomeEducationArt();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          right: 12,
          bottom: 17,
          child: Transform.rotate(
            angle: -.04,
            child: Container(
              width: 116,
              height: 21,
              decoration: BoxDecoration(
                color: const Color(0xFF184E78),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        ),
        Positioned(
          right: 24,
          bottom: 39,
          child: Container(
            width: 102,
            height: 19,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFDCE2DF)),
            ),
          ),
        ),
        Positioned(
          right: 14,
          bottom: 59,
          child: Container(
            width: 116,
            height: 21,
            decoration: BoxDecoration(
              color: const Color(0xFF1E6B98),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
        const Positioned(
          right: 28,
          bottom: 78,
          child: Icon(Icons.school_rounded, color: Color(0xFF173044), size: 77),
        ),
        Positioned(
          left: 8,
          bottom: 18,
          child: Container(
            width: 31,
            height: 51,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .9),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(5),
                bottom: Radius.circular(10),
              ),
              border: Border.all(color: const Color(0xFFE0E5E1)),
            ),
            child: const Icon(
              Icons.edit_rounded,
              color: Color(0xFFF2A52B),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFE8EBEE)),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 23, color: Color(0xFF607083)),
              SizedBox(width: 11),
              Expanded(
                child: Text(
                  context.l10n.homeSearchHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF7A858F),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.tune_rounded, size: 21, color: Color(0xFF15806C)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroFeatureRow extends StatelessWidget {
  const _HeroFeatureRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _HeroFeature(
            icon: Icons.verified_user_outlined,
            label: 'Trusted\npreparation',
          ),
        ),
        _HeroFeatureDivider(),
        Expanded(
          child: _HeroFeature(
            icon: Icons.bar_chart_rounded,
            label: 'Exam-focused\ncontent',
          ),
        ),
        _HeroFeatureDivider(),
        Expanded(
          child: _HeroFeature(
            icon: Icons.menu_book_rounded,
            label: 'Bilingual\nsupport',
          ),
        ),
      ],
    );
  }
}

class _HeroFeature extends StatelessWidget {
  const _HeroFeature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFCD34D)),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: .9),
            fontSize: 8.8,
            height: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HeroFeatureDivider extends StatelessWidget {
  const _HeroFeatureDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: .20),
    );
  }
}

class _HeroPageDots extends StatelessWidget {
  const _HeroPageDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (index) => Container(
          width: index == 0 ? 9 : 7,
          height: index == 0 ? 9 : 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: index == 0
                ? const Color(0xFF073A78)
                : const Color(0xFFD9E1EA),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _PunjabLandmarkPainter extends CustomPainter {
  const _PunjabLandmarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = const Color(0xFFE4A534).withValues(alpha: .78);
    final warm = Paint()
      ..color = const Color(0xFFF8CE78).withValues(alpha: .72);
    final dark = Paint()
      ..color = const Color(0xFF061B35).withValues(alpha: .46);

    final baseY = size.height * .77;
    final left = size.width * .55;

    canvas.drawRect(Rect.fromLTRB(left, baseY, size.width, size.height), dark);

    void tower(double cx, double width, double height) {
      final bodyTop = baseY - height * .62;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, (baseY + bodyTop) / 2),
          width: width,
          height: baseY - bodyTop,
        ),
        gold,
      );
      final domeRect = Rect.fromCenter(
        center: Offset(cx, bodyTop - height * .08),
        width: width * 1.05,
        height: height * .30,
      );
      canvas.drawOval(domeRect, warm);
      final finial = Paint()
        ..color = const Color(0xFFFCD34D).withValues(alpha: .88)
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(cx, domeRect.top - 12),
        Offset(cx, domeRect.top + 2),
        finial,
      );
      canvas.drawCircle(Offset(cx, domeRect.top - 13), 2.1, finial);
    }

    tower(size.width * .76, size.width * .13, size.height * .60);
    tower(size.width * .60, size.width * .075, size.height * .35);
    tower(size.width * .91, size.width * .075, size.height * .36);

    final facade = Rect.fromLTRB(
      size.width * .56,
      size.height * .60,
      size.width * .98,
      baseY,
    );
    canvas.drawRect(facade, gold);

    final cut = Paint()..color = const Color(0xFF0B355D).withValues(alpha: .72);
    for (var i = 0; i < 7; i++) {
      final x = facade.left + 10 + i * ((facade.width - 20) / 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, facade.bottom - 19),
            width: 9,
            height: 24,
          ),
          const Radius.circular(5),
        ),
        cut,
      );
    }

    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFCD34D).withValues(alpha: .22),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * .80, size.height * .38),
              radius: size.width * .30,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * .80, size.height * .38),
      size.width * .30,
      glow,
    );
  }

  @override
  bool shouldRepaint(covariant _PunjabLandmarkPainter oldDelegate) => false;
}

IconData _homeIconFromName(
  String value, {
  IconData fallback = Icons.apps_rounded,
}) {
  switch (value.trim().toLowerCase()) {
    case 'school':
    case 'teaching':
      return Icons.school_rounded;
    case 'bank':
    case 'banking':
      return Icons.account_balance_rounded;
    case 'railway':
    case 'train':
      return Icons.train_rounded;
    case 'defence':
      return Icons.shield_rounded;
    case 'government':
    case 'govt':
      return Icons.apartment_rounded;
    case 'learn':
    case 'book':
      return Icons.menu_book_rounded;
    case 'test':
    case 'quiz':
      return Icons.quiz_rounded;
    case 'news':
    case 'current_affairs':
      return Icons.newspaper_rounded;
    case 'star':
      return Icons.star_rounded;
    case 'brain':
      return Icons.psychology_alt_rounded;
    case 'bell':
      return Icons.notifications_rounded;
    case 'sparkles':
      return Icons.auto_awesome_rounded;
    case 'grid':
      return Icons.grid_view_rounded;
    case 'location':
    case 'punjab':
      return Icons.location_on_rounded;
    default:
      return fallback;
  }
}

class _ExamCategoryPresentation {
  const _ExamCategoryPresentation({
    required this.label,
    required this.routeFamily,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.iconUrl,
    required this.imageUrl,
    required this.embeddedIconBase64,
  });

  final String label;
  final String routeFamily;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color background;
  final Color foreground;
  final String iconUrl;
  final String imageUrl;
  final String embeddedIconBase64;
}

class _ExamCategoriesGrid extends StatelessWidget {
  const _ExamCategoriesGrid({
    required this.onOpen,
    this.families = const [],
    this.overrides = const {},
    this.officialIconUrls = const {},
    this.layout = '',
    this.columns = 0,
  });

  final ValueChanged<String> onOpen;
  final List<MobileFeaturedExamFamily> families;
  final Map<String, MobileHomeItemOverride> overrides;
  final Map<String, String> officialIconUrls;
  final String layout;
  final int columns;

  static (String, IconData, Color, Color) _visual(
    MobileFeaturedExamFamily family,
  ) {
    final key = (family.code + ' ' + family.name).toLowerCase();
    if (key.contains('punjab')) {
      return (
        family.name,
        Icons.location_on_rounded,
        const Color(0xFFFFEFEF),
        const Color(0xFFF04452),
      );
    }
    if (key.contains('ssc') || key.contains('staff selection')) {
      return (
        family.name,
        Icons.workspace_premium_rounded,
        const Color(0xFFEAF8F2),
        const Color(0xFF11966F),
      );
    }
    if (key.contains('bank')) {
      return (
        family.name,
        Icons.account_balance_rounded,
        const Color(0xFFECF4FF),
        const Color(0xFF1672E8),
      );
    }
    if (key.contains('rail')) {
      return (
        family.name,
        Icons.train_rounded,
        const Color(0xFFF3EEFF),
        const Color(0xFF7248E8),
      );
    }
    if (key.contains('teach')) {
      return (
        family.name,
        Icons.school_rounded,
        const Color(0xFFFFF5E8),
        const Color(0xFFF28A19),
      );
    }
    if (key.contains('defen')) {
      return (
        family.name,
        Icons.shield_rounded,
        const Color(0xFFEAF8F2),
        const Color(0xFF159D73),
      );
    }
    if (key.contains('pcs') || key.contains('state')) {
      return (
        family.name,
        Icons.apartment_rounded,
        const Color(0xFFFFEEEE),
        const Color(0xFFF04452),
      );
    }
    return (
      family.name,
      Icons.grid_view_rounded,
      const Color(0xFFF1F4F8),
      const Color(0xFF718096),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = families
        .where((family) => !(overrides[family.id]?.hidden ?? false))
        .take(12)
        .map((family) {
          final base = _visual(family);
          final override = overrides[family.id];
          final embeddedIcon = embeddedOfficialIconForFamily(
            code: family.code,
            name: family.name,
          );
          final storageIcon = officialIconForExamFamily(
            code: family.code,
            name: family.name,
            urls: officialIconUrls,
          );
          return _ExamCategoryPresentation(
            label: override?.title.trim().isNotEmpty == true
                ? override!.title
                : _homeFamilyLabel(context, family),
            routeFamily: family.code.trim().isNotEmpty
                ? family.code
                : family.name,
            subtitle: override?.subtitle ?? '',
            badge: override?.badge ?? '',
            icon: override?.iconName.trim().isNotEmpty == true
                ? _homeIconFromName(override!.iconName, fallback: base.$2)
                : base.$2,
            background: base.$3,
            foreground: base.$4,
            iconUrl: storageIcon.isNotEmpty
                ? storageIcon
                : family.iconUrl.trim().isNotEmpty
                ? family.iconUrl
                : (override?.iconUrl ?? ''),
            imageUrl: override?.imageUrl ?? '',
            embeddedIconBase64: embeddedIcon,
          );
        })
        .toList(growable: false);

    final scaler = MediaQuery.textScalerOf(context);
    final textGrowth = (scaler.scale(52) - 52)
        .clamp(0.0, double.infinity)
        .toDouble();
    if (layout.trim().toLowerCase() == 'horizontal') {
      return SizedBox(
        height: 126.0 + textGrowth,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, index) => SizedBox(
            width: 102,
            child: _ExamCategoryTile(
              item: items[index],
              onTap: () => onOpen(items[index].routeFamily),
              showDetails: false,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final requestedColumns = columns <= 0 ? 4 : columns.clamp(2, 4).toInt();
        final effectiveColumns = constraints.maxWidth < 260
            ? 2
            : requestedColumns;
        final width =
            (constraints.maxWidth - gap * (effectiveColumns - 1)) /
            effectiveColumns;
        final wide = constraints.maxWidth >= 560;
        final minTileHeight = (wide ? 125.0 : 106.0) + textGrowth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: items
              .map(
                (item) => SizedBox(
                  width: width,
                  height: width.clamp(minTileHeight, double.infinity).toDouble(),
                  child: _ExamCategoryTile(
                    item: item,
                    onTap: () => onOpen(item.routeFamily),
                    showDetails: effectiveColumns <= 2,
                    markSize: wide ? 54 : 40,
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

Uint8List? _decodeEmbeddedOfficialIcon(String value) {
  if (value.isEmpty) return null;
  try {
    var normalized = value.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
    normalized = normalized.replaceAll('=', '');
    final remainder = normalized.length % 4;
    if (remainder != 0) {
      normalized = normalized.padRight(
        normalized.length + (4 - remainder),
        '=',
      );
    }
    return base64Decode(normalized);
  } catch (_) {
    return null;
  }
}

class _ExamCategoryTile extends StatelessWidget {
  const _ExamCategoryTile({
    required this.item,
    required this.onTap,
    required this.showDetails,
    this.markSize = 40,
  });

  final _ExamCategoryPresentation item;
  final VoidCallback onTap;
  final bool showDetails;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(14);
    final embeddedBytes = _decodeEmbeddedOfficialIcon(item.embeddedIconBase64);
    Widget pendingIcon(BuildContext context, Widget child, int? frame, bool synchronous) {
      if (frame != null) return child;
      return SizedBox.square(dimension: markSize,
        child: Icon(item.icon, color: item.foreground, size: markSize * .8));
    }
    final visual = embeddedBytes != null
        ? Image.memory(
            embeddedBytes,
            width: markSize,
            height: markSize,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            frameBuilder: pendingIcon,
            errorBuilder: (_, __, ___) =>
                Icon(item.icon, color: item.foreground, size: markSize * .8),
          )
        : item.imageUrl.trim().isNotEmpty
        ? ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item.imageUrl,
              width: markSize,
              height: markSize,
              fit: BoxFit.cover,
              frameBuilder: pendingIcon,
            errorBuilder: (_, __, ___) =>
                  Icon(item.icon, color: item.foreground, size: markSize * .8),
            ),
          )
        : item.iconUrl.trim().isNotEmpty
        ? Image.network(
            item.iconUrl,
            width: markSize,
            height: markSize,
            fit: BoxFit.contain,
            frameBuilder: pendingIcon,
            errorBuilder: (_, __, ___) =>
                Icon(item.icon, color: item.foreground, size: markSize * .8),
          )
        : Icon(item.icon, color: item.foreground, size: markSize * .8);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFE8EBEE), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x090C131F),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.badge.trim().isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .74),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: item.foreground,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                visual,
                const SizedBox(height: 4),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF0F2147),
                    fontWeight: FontWeight.w800,
                    fontSize: markSize > 40 ? 14 : 12,
                    height: 1.15,
                  ),
                ),
                if (showDetails && item.subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF718096),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedSeriesRail extends StatelessWidget {
  const _FeaturedSeriesRail({required this.exams, required this.onOpen});

  final List<Exam> exams;
  final ValueChanged<Exam> onOpen;

  @override
  Widget build(BuildContext context) {
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return SizedBox(
      height: largeText ? 250 : 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: exams.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) => SizedBox(
          width: 300,
          child: _FeaturedSeriesCard(
            exam: exams[index],
            alternate: index.isOdd,
            onTap: () => onOpen(exams[index]),
          ),
        ),
      ),
    );
  }
}

class _FeaturedSeriesCard extends StatelessWidget {
  const _FeaturedSeriesCard({
    required this.exam,
    required this.alternate,
    required this.onTap,
  });

  final Exam exam;
  final bool alternate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final durationMinutes = (exam.durationInSeconds / 60).round();
    final marks = exam.totalMarks == exam.totalMarks.roundToDouble()
        ? '${exam.totalMarks.round()}'
        : exam.totalMarks.toStringAsFixed(1);
    final foreground = alternate ? const Color(0xFF152746) : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: alternate
                  ? const [Color(0xFFFFF0C6), Color(0xFFFFF9E8)]
                  : const [Color(0xFF04366B), Color(0xFF075A98)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: alternate
                  ? const Color(0xFFE7C879).withValues(alpha: .42)
                  : Colors.white.withValues(alpha: .08),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F2745).withValues(alpha: 0.13),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -6,
                top: 23,
                child: Icon(
                  _seriesArtworkIcon(exam),
                  size: 96,
                  color: alternate
                      ? const Color(0xFFB48220).withValues(alpha: .12)
                      : Colors.white.withValues(alpha: .10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 16, 15, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: alternate
                              ? const Color(0xFF8C6A2A).withValues(alpha: .50)
                              : Colors.white.withValues(alpha: .45),
                        ),
                      ),
                      child: Text(
                        'TEST SERIES',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: alternate
                              ? const Color(0xFF72531B)
                              : Colors.white.withValues(alpha: .88),
                          fontWeight: FontWeight.w900,
                          letterSpacing: .7,
                          fontSize: 9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 208,
                      child: Text(
                        exam.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.premiumHeading(
                          theme.textTheme.titleLarge,
                        ).copyWith(color: foreground, height: 1.06),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${exam.category} · ${exam.difficulty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground.withValues(alpha: .74),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.quiz_outlined,
                            value: '${exam.totalQuestions}',
                            label: context.l10n.homeQuestions,
                            light: alternate,
                          ),
                        ),
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.schedule_rounded,
                            value: context.l10n.minutesShort(durationMinutes),
                            label: context.l10n.homeDuration,
                            light: alternate,
                          ),
                        ),
                        Expanded(
                          child: _SeriesMetric(
                            icon: Icons.emoji_events_outlined,
                            value: marks,
                            label: context.l10n.homeMarks,
                            light: alternate,
                          ),
                        ),
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: alternate
                              ? const Color(0xFF0F2147)
                              : Colors.white.withValues(alpha: 0.16),
                          child: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _seriesArtworkIcon(Exam exam) {
  final haystack = '${exam.title} ${exam.category}'.toLowerCase();
  if (haystack.contains('police') || haystack.contains('defence')) {
    return Icons.shield_rounded;
  }
  if (haystack.contains('bank')) return Icons.account_balance_rounded;
  if (haystack.contains('rail')) return Icons.train_rounded;
  if (haystack.contains('teacher') || haystack.contains('teaching')) {
    return Icons.school_rounded;
  }
  return Icons.workspace_premium_rounded;
}

class _SeriesMetric extends StatelessWidget {
  const _SeriesMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.light,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? const Color(0xFF233A5C) : Colors.white;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color.withValues(alpha: .90)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: .68),
            fontSize: 8.5,
          ),
        ),
      ],
    );
  }
}

class _ContinueLearningCard extends StatelessWidget {
  const _ContinueLearningCard({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onRetry,
  });

  final _ActionState state;
  final ValueChanged<HomePrimaryAction> onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.loading) return const _LoadingCard(height: 104);
    if (state.error || state.action == null) {
      return _ErrorCard(
        title: context.l10n.homeContinueUnavailable,
        onRetry: onRetry,
      );
    }

    final action = state.action!;
    if (action.kind == HomePrimaryActionKind.reviseDue) {
      return _RevisionSpotlight(action: action, onOpen: () => onOpen(action));
    }
    final theme = Theme.of(context);

    return _SurfaceCard(
      onTap: () => onOpen(action),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
          final compact = constraints.maxWidth < 330;

          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                action.eyebrow.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF526B91),
                  fontWeight: FontWeight.w900,
                  letterSpacing: .75,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                action.title,
                maxLines: largeText ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F2147),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                action.description,
                maxLines: largeText ? 4 : 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      action.actionLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF0F2147),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Color(0xFF1672E8),
                  ),
                ],
              ),
            ],
          );

          if (largeText || compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _LearningIcon(),
                const SizedBox(height: 12),
                details,
              ],
            );
          }

          return Row(
            children: [
              const _LearningIcon(),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: details),
              const SizedBox(width: AppSpacing.md),
              const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFF073A78),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LearningIcon extends StatelessWidget {
  const _LearningIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFE9F3FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        color: Color(0xFF1672E8),
        size: 31,
      ),
    );
  }
}

class _RevisionSpotlight extends StatelessWidget {
  const _RevisionSpotlight({required this.action, required this.onOpen});

  final HomePrimaryAction action;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF0F2147),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFCD34D),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Text(
                  action.eyebrow.toUpperCase(),
                  style: textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF0F2147),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              action.title,
              style: textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              action.description,
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFD9E3EF),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFCD34D),
                foregroundColor: const Color(0xFF0F2147),
                minimumSize: const Size(double.infinity, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(action.actionLabel)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayActivityCard extends StatelessWidget {
  const _TodayActivityCard({
    required this.results,
    required this.now,
    required this.onTap,
  });

  final List<Result> results;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final today = now.toLocal();
    var completed = 0;
    var correct = 0;
    var answered = 0;
    for (final result in results) {
      if (!DateUtils.isSameDay(today, result.calculatedAt.toLocal())) continue;
      completed++;
      correct += result.correctCount;
      answered += result.correctCount + result.incorrectCount;
    }
    final accuracy = answered == 0
        ? '—'
        : '${(100 * correct / answered).clamp(0, 100).round()}%';
    final l10n = context.l10n;
    final tests = _ActivityMetric(
      value: '$completed',
      label: l10n.homeActivityTestsCompleted,
    );
    final score = _ActivityMetric(value: accuracy, label: l10n.resultAccuracy);
    const divider = Color(0xFFE5E9F0);
    const navy = Color(0xFF0F2147);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: divider),
        borderRadius: BorderRadius.circular(19),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(14) > 20;
                if (largeText || constraints.maxWidth < 230) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [tests, const SizedBox(height: 12), score],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: tests),
                      const VerticalDivider(
                        width: 24,
                        thickness: 1,
                        color: divider,
                      ),
                      Expanded(child: score),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: divider),
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                foregroundColor: navy,
                minimumSize: const Size(0, 48),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.homeActivityViewResults)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityMetric extends StatelessWidget {
  const _ActivityMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: textTheme.headlineSmall?.copyWith(
            color: const Color(0xFF0F2147),
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
        ),
      ],
    );
  }
}

class _ActionState {
  const _ActionState({this.action, this.loading = false, this.error = false});

  final HomePrimaryAction? action;
  final bool loading;
  final bool error;
}

_ActionState _resolveActionState({
  required AsyncValue<List<Exam>> activeAsync,
  required AsyncValue<List<Result>> resultsAsync,
  required AsyncValue<List<Exam>> availableAsync,
  required bool companionLoading,
  required int dueRevisionCount,
  required DateTime now,
  required List<Exam> activeTests,
  required List<Result> results,
  required List<Exam> availableTests,
}) {
  if (activeAsync.isLoading && activeTests.isEmpty) {
    return const _ActionState(loading: true);
  }
  if (activeTests.isNotEmpty) {
    return _ActionState(
      action: resolveHomePrimaryAction(
        activeTests: activeTests,
        results: results,
        availableTests: availableTests,
        dueRevisionCount: dueRevisionCount,
        now: now,
      ),
    );
  }
  if (resultsAsync.isLoading && results.isEmpty) {
    return const _ActionState(loading: true);
  }

  final provisional = resolveHomePrimaryAction(
    activeTests: activeTests,
    results: results,
    availableTests: availableTests,
    now: now,
  );
  if (provisional.kind == HomePrimaryActionKind.reviewResult) {
    return _ActionState(action: provisional);
  }
  if (companionLoading) return const _ActionState(loading: true);

  final revisionAware = resolveHomePrimaryAction(
    activeTests: activeTests,
    results: results,
    availableTests: availableTests,
    dueRevisionCount: dueRevisionCount,
    now: now,
  );
  if (revisionAware.kind == HomePrimaryActionKind.reviseDue) {
    return _ActionState(action: revisionAware);
  }
  if (availableAsync.isLoading && availableTests.isEmpty) {
    return const _ActionState(loading: true);
  }
  if (activeAsync.hasError &&
      resultsAsync.hasError &&
      availableAsync.hasError) {
    return const _ActionState(error: true);
  }
  return _ActionState(action: revisionAware);
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.greeting,
    required this.dateLabel,
    required this.photoUrl,
    required this.onSearch,
    required this.onNotifications,
    required this.notificationUnreadCount,
    required this.onProfile,
  });

  final String name;
  final String greeting;
  final String dateLabel;
  final String? photoUrl;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final int notificationUnreadCount;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = photoUrl?.trim();
    final hasPhoto = imageUrl != null && imageUrl.isNotEmpty;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    TextStyle wordmarkStyle(bool wide) =>
        AppTypography.premiumHeading(theme.textTheme.headlineSmall).copyWith(
          color: const Color(0xFF0C131F),
          fontSize: wide ? 28 : 24,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.45,
        );

    Widget brand(bool wide, TextStyle style) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: wide ? 46 : 38,
          height: wide ? 48 : 40,
          child: const CustomPaint(painter: _ExamtreeMarkPainter()),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            'Examtree',
            maxLines: 1,
            softWrap: false,
            style: style,
          ),
        ),
      ],
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppLanguageButton(),
        _HeaderButton(
          icon: Icons.search_rounded,
          tooltip: context.l10n.homeSearchTests,
          onTap: onSearch,
        ),
        const SizedBox(width: 2),
        _NotificationButton(
          onTap: onNotifications,
          unreadCount: notificationUnreadCount,
        ),
        const SizedBox(width: 7),
        Semantics(
          button: true,
          label: context.l10n.homeOpenProfile,
          child: InkWell(
            onTap: onProfile,
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 21,
              backgroundColor: const Color(0xFFEAF2FB),
              backgroundImage: hasPhoto ? NetworkImage(imageUrl) : null,
              foregroundColor: const Color(0xFF0F2147),
              child: hasPhoto
                  ? null
                  : Text(
                      name.isEmpty ? 'S' : name[0].toUpperCase(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label: '$greeting, $name. $dateLabel.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 560;
          final style = wordmarkStyle(wide);
          final wordmark = brand(wide, style);
          final label = TextPainter(
            text: TextSpan(text: 'Examtree', style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          // Reserve room for the logo, language, search, bell and profile.
          final requiredWidth = label.width + (wide ? 55 : 47) + 200;
          label.dispose();
          if (largeText || constraints.maxWidth < requiredWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(alignment: Alignment.centerLeft, child: wordmark),
                const SizedBox(height: 6),
                Align(alignment: Alignment.centerRight, child: actions),
              ],
            );
          }
          return Row(children: [Expanded(child: wordmark), actions]);
        },
      ),
    );
  }
}

// Vector paths and colors from the website's /examtree-mark.svg (128 × 112).
// Keep the same proportions when the Home header changes size.
class _ExamtreeMarkPainter extends CustomPainter {
  const _ExamtreeMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const sourceSize = Size(128, 112);
    final fitted = applyBoxFit(BoxFit.contain, sourceSize, size).destination;
    canvas.save();
    canvas.translate(
      (size.width - fitted.width) / 2,
      (size.height - fitted.height) / 2,
    );
    canvas.scale(
      fitted.width / sourceSize.width,
      fitted.height / sourceSize.height,
    );

    final book = Path()
      ..moveTo(5, 34)
      ..quadraticBezierTo(5, 32, 8, 33)
      ..cubicTo(29, 37, 49, 44, 57, 56)
      ..quadraticBezierTo(62, 64, 62, 77)
      ..lineTo(62, 107)
      ..cubicTo(48, 94, 33, 93, 19, 88)
      ..quadraticBezierTo(12, 85, 10, 76)
      ..close()
      ..moveTo(123, 34)
      ..quadraticBezierTo(123, 32, 120, 33)
      ..cubicTo(99, 37, 79, 44, 71, 56)
      ..quadraticBezierTo(66, 64, 66, 77)
      ..lineTo(66, 107)
      ..cubicTo(80, 94, 95, 93, 109, 88)
      ..quadraticBezierTo(116, 85, 118, 76)
      ..close();
    canvas.drawPath(book, Paint()..color = const Color(0xFF183454));

    final spark = Path()
      ..moveTo(64, 4)
      ..cubicTo(69, 16, 73, 20, 83, 25)
      ..cubicTo(73, 30, 69, 34, 64, 46)
      ..cubicTo(59, 34, 55, 30, 45, 25)
      ..cubicTo(55, 20, 59, 16, 64, 4)
      ..close();
    canvas.drawPath(spark, Paint()..color = const Color(0xFFFFBA0A));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ExamtreeMarkPainter oldDelegate) => false;
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.onTap, required this.unreadCount});

  final VoidCallback onTap;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = unreadCount > 99 ? '99+' : '$unreadCount';
    return Semantics(
      button: true,
      label: unreadCount > 0
          ? context.l10n.homeNotificationsUnreadA11y(unreadCount)
          : context.l10n.homeNotificationsNoneA11y,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _HeaderButton(
            icon: Icons.notifications_none_rounded,
            tooltip: unreadCount > 0
                ? context.l10n.homeNotificationsUnread(unreadCount)
                : context.l10n.homeNotifications,
            onTap: onTap,
          ),
          if (unreadCount > 0)
            Positioned(
              right: 1,
              top: 1,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF04452),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  badgeLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: const Color(0xFF082A52),
        backgroundColor: Colors.transparent,
      ),
      icon: Icon(icon, size: 27),
    );
  }
}

class _NextActionHero extends StatelessWidget {
  const _NextActionHero({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onRetry,
  });

  final _ActionState state;
  final ValueChanged<HomePrimaryAction> onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.loading) return const _HeroLoading();
    if (state.error) {
      return _ErrorCard(
        title: context.l10n.homeNextActionFailed,
        onRetry: onRetry,
      );
    }

    final action = state.action!;
    final theme = Theme.of(context);
    final metadata = _actionMetadata(context, action);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF6D4AE8), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -48,
            top: -56,
            child: _DecorativeOrb(size: 154, opacity: 0.09),
          ),
          Positioned(
            right: 34,
            bottom: -62,
            child: _DecorativeOrb(size: 122, opacity: 0.07),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        action.eyebrow.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.75,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _actionIcon(action.kind),
                      color: Colors.white.withValues(alpha: 0.84),
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  action.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                    letterSpacing: -0.65,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  action.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    height: 1.4,
                  ),
                ),
                if (metadata.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: metadata
                        .map((item) => _HeroMeta(text: item))
                        .toList(growable: false),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => onOpen(action),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(action.actionLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeOrb extends StatelessWidget {
  const _DecorativeOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onTests,
    required this.onQuiz,
    required this.onPapers,
    required this.onBookmarks,
  });

  final VoidCallback onTests;
  final VoidCallback onQuiz;
  final VoidCallback onPapers;
  final VoidCallback onBookmarks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.assignment_rounded,
            label: 'Mock Test',
            background: AppColors.skyContainer,
            foreground: AppColors.onSkyContainer,
            onTap: onTests,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickAction(
            icon: Icons.track_changes_rounded,
            label: 'Daily Quiz',
            background: AppColors.mintContainer,
            foreground: AppColors.onMintContainer,
            onTap: onQuiz,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickAction(
            icon: Icons.inventory_2_outlined,
            label: 'PYQs',
            background: AppColors.amberContainer,
            foreground: AppColors.onAmberContainer,
            onTap: onPapers,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickAction(
            icon: Icons.bookmark_border_rounded,
            label: 'Bookmarks',
            background: AppColors.tertiaryContainer,
            foreground: AppColors.onTertiaryContainer,
            onTap: onBookmarks,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _softShadow(),
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: foreground, size: 22),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.action,
    this.onAction,
    this.subtitle = '',
    this.iconName = '',
    this.iconUrl = '',
  });

  final String title;
  final String subtitle;
  final String? action;
  final VoidCallback? onAction;
  final String iconName;
  final String iconUrl;

  Widget _legacyHeader(BuildContext context) {
    final titleText = Text(
      title,
      style: AppTypography.premiumHeading(
        Theme.of(context).textTheme.titleLarge,
      ).copyWith(color: const Color(0xFF0F2147)),
    );
    final titleWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (iconUrl.trim().isNotEmpty)
          Image.network(
            iconUrl,
            width: 22,
            height: 22,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              _homeIconFromName(iconName),
              size: 22,
              color: const Color(0xFF0F2147),
            ),
          )
        else if (iconName.trim().isNotEmpty)
          Icon(
            _homeIconFromName(iconName),
            size: 22,
            color: const Color(0xFF0F2147),
          ),
        if (iconName.trim().isNotEmpty || iconUrl.trim().isNotEmpty)
          const SizedBox(width: 7),
        Flexible(child: titleText),
      ],
    );
    if (action == null || onAction == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: titleWidget,
      );
    }
    final actionWidget = TextButton(
      onPressed: onAction,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(action!),
    );
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    if (largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleWidget,
          const SizedBox(height: 2),
          Align(alignment: Alignment.centerRight, child: actionWidget),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: titleWidget),
        actionWidget,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (subtitle.trim().isEmpty) return _legacyHeader(context);

    final theme = Theme.of(context);
    final titleWidget = Row(
      children: [
        if (iconUrl.trim().isNotEmpty)
          Image.network(
            iconUrl,
            width: 22,
            height: 22,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              _homeIconFromName(iconName),
              size: 22,
              color: const Color(0xFF0F2147),
            ),
          )
        else if (iconName.trim().isNotEmpty)
          Icon(
            _homeIconFromName(iconName),
            size: 22,
            color: const Color(0xFF0F2147),
          ),
        if (iconName.trim().isNotEmpty || iconUrl.trim().isNotEmpty)
          const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: AppTypography.premiumHeading(theme.textTheme.titleLarge)
                .copyWith(color: const Color(0xFF0F2147)),
          ),
        ),
      ],
    );
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleWidget,
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: const Color(0xFF718096),
            height: 1.3,
          ),
        ),
      ],
    );
    if (action == null || onAction == null) return heading;
    final actionWidget = TextButton(
      onPressed: onAction,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(action!),
    );
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    if (largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading,
          const SizedBox(height: 2),
          Align(alignment: Alignment.centerRight, child: actionWidget),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: heading),
        const SizedBox(width: 8),
        actionWidget,
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    super.key,
    required this.analytics,
    required this.onTap,
  });

  final Analytics analytics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accuracy = analytics.averageAccuracy.clamp(0, 100).toDouble();
    return _SurfaceCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 74,
                height: 74,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: accuracy / 100,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Text(
                        '${accuracy.round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.resultAccuracy,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      accuracy >= 75
                          ? context.l10n.homeStrongMomentum
                          : accuracy >= 55
                          ? context.l10n.homeKeepConsistency
                          : context.l10n.homeFocusAccuracy,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: accuracy / 100,
                        minHeight: 7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  value: '${analytics.totalTestsAttempted}',
                  label: context.l10n.homeTests,
                ),
              ),
              _VerticalMetricDivider(),
              Expanded(
                child: _Metric(
                  value: '${analytics.averageScore.round()}%',
                  label: context.l10n.homeAvgScore,
                ),
              ),
              _VerticalMetricDivider(),
              Expanded(
                child: _Metric(
                  value: '${analytics.averageTimePerQuestion}s',
                  label: context.l10n.homePerQuestion,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _VerticalMetricDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 38,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _ExamRail extends StatelessWidget {
  const _ExamRail({super.key, required this.exams, required this.onOpen});

  final List<Exam> exams;
  final ValueChanged<Exam> onOpen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: exams.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final exam = exams[index];
          return SizedBox(
            width: 278,
            child: _ExamCard(exam: exam, onTap: () => onOpen(exam)),
          );
        },
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam, required this.onTap});

  final Exam exam;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = isHomeSelectedExam(exam);
    final paid = exam.status.trim().toLowerCase() == 'paid';
    return _SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryContainer
                      : AppColors.skyContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: selected
                      ? AppColors.onPrimaryContainer
                      : AppColors.onSkyContainer,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: paid
                      ? AppColors.tertiaryContainer
                      : AppColors.mintContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  paid ? 'PREMIUM' : 'AVAILABLE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: paid
                        ? AppColors.onTertiaryContainer
                        : AppColors.onMintContainer,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            exam.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              _TinyMeta(
                icon: Icons.quiz_outlined,
                text: context.l10n.homeQs(exam.totalQuestions),
              ),
              const SizedBox(width: AppSpacing.md),
              _TinyMeta(
                icon: Icons.schedule_rounded,
                text: context.l10n.minutesShort(
                  (exam.durationInSeconds / 60).ceil(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TinyMeta extends StatelessWidget {
  const _TinyMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(19);
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: child,
    );
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: radius,
          border: Border.all(color: const Color(0xFFE7EDF4)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F2147).withValues(alpha: .055),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: onTap == null
            ? content
            : InkWell(onTap: onTap, borderRadius: radius, child: content),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.title, required this.onRetry});

  final String title;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title)),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

class _EmptyRecommendations extends StatelessWidget {
  const _EmptyRecommendations({
    required this.catalogueEmpty,
    required this.onBrowse,
    this.emptyText,
  });

  final bool catalogueEmpty;
  final VoidCallback onBrowse;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final message = Text(
      catalogueEmpty
          ? (emptyText ?? context.l10n.homeNoTests)
          : context.l10n.homeCaughtUp,
    );
    final browse = TextButton(
      onPressed: onBrowse,
      child: Text(context.l10n.homeBrowse),
    );
    final icon = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.skyContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.explore_rounded,
        color: AppColors.onSkyContainer,
      ),
    );
    return _SurfaceCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (MediaQuery.textScalerOf(context).scale(14) > 20 ||
              constraints.maxWidth < 230) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    icon,
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: message),
                  ],
                ),
                browse,
              ],
            );
          }
          return Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: message),
              browse,
            ],
          );
        },
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        boxShadow: _softShadow(),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _HeroLoading extends StatelessWidget {
  const _HeroLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 236,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

List<BoxShadow> _softShadow() => [
  BoxShadow(
    color: AppColors.shadow.withValues(alpha: 0.055),
    blurRadius: 22,
    offset: const Offset(0, 7),
  ),
];

List<String> _actionMetadata(BuildContext context, HomePrimaryAction action) {
  final l10n = context.l10n;
  final exam = action.exam;
  if (exam != null) {
    return [
      l10n.resultQuestionsCount(exam.totalQuestions),
      l10n.minutesShort((exam.durationInSeconds / 60).ceil()),
    ];
  }
  final result = action.result;
  if (result != null) {
    return [
      l10n.homeScorePct(result.percentageScore.round()),
      l10n.homeAccuracyPct(result.accuracy.round()),
    ];
  }
  if (action.dueRevisionCount > 0) {
    return [l10n.homeDue(action.dueRevisionCount)];
  }
  return const [];
}

IconData _actionIcon(HomePrimaryActionKind kind) => switch (kind) {
  HomePrimaryActionKind.resumeTest => Icons.play_arrow_rounded,
  HomePrimaryActionKind.reviewResult => Icons.rate_review_rounded,
  HomePrimaryActionKind.reviseDue => Icons.replay_circle_filled_rounded,
  HomePrimaryActionKind.startTest => Icons.rocket_launch_rounded,
  HomePrimaryActionKind.browseTests => Icons.explore_rounded,
};

void _openAction(BuildContext context, HomePrimaryAction action) {
  switch (action.kind) {
    case HomePrimaryActionKind.resumeTest:
      context.push('/test-attempt', extra: action.exam!.id);
      return;
    case HomePrimaryActionKind.reviewResult:
      context.push('/review', extra: action.result!.attemptId);
      return;
    case HomePrimaryActionKind.reviseDue:
      context.push('/daily');
      return;
    case HomePrimaryActionKind.startTest:
      context.push('/exam-details', extra: action.exam!.id);
      return;
    case HomePrimaryActionKind.browseTests:
      context.go('/exams');
      return;
  }
}

String? _displayName(String? displayName, String? email) {
  final name = displayName?.trim();
  if (name != null && name.isNotEmpty) return name.split(RegExp(r'\s+')).first;
  final localPart = email?.split('@').first.trim();
  if (localPart != null && localPart.isNotEmpty) return localPart;
  return null;
}

String _greeting(BuildContext context, DateTime now) {
  final l10n = context.l10n;
  if (now.hour < 12) return l10n.homeGoodMorning;
  if (now.hour < 17) return l10n.homeGoodAfternoon;
  return l10n.homeGoodEvening;
}

class _DailyRing extends StatelessWidget {
  const _DailyRing({required this.count, required this.target});
  final int? count;
  final int? target;

  @override
  Widget build(BuildContext context) {
    final goal = target ?? 0;
    final value = goal > 0 ? ((count ?? 0) / goal).clamp(0.0, 1.0).toDouble() : 0.0;
    return Material(
      color: const Color(0xFFFFF5D6),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/daily'),
        child: Padding(padding: const EdgeInsets.all(8),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Daily goal', style: studyTitle.copyWith(fontSize: 13), textAlign: TextAlign.center),
            const SizedBox(height: 14),
            SizedBox.square(dimension: 56, child: Stack(fit: StackFit.expand, children: [
              CircularProgressIndicator(value: value, strokeWidth: 6,
                color: const Color(0xFFF59E0B), backgroundColor: const Color(0xFFFDE68A)),
              Center(child: FittedBox(child: Text(goal > 0 ? '${(value * 100).round()}%' : '—', style: studyTitle))),
            ])),
            const SizedBox(height: 12),
            Text(goal > 0 ? '${count ?? 0}/$goal' : context.l10n.homeRevision, textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
