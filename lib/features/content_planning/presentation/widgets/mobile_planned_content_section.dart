import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/mobile_analytics_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/mobile_content_plan_item.dart';
import '../mobile_content_planning_providers.dart';

class MobilePlannedContentSection extends ConsumerWidget {
  const MobilePlannedContentSection({
    super.key,
    required this.slotKey,
    this.title = 'Featured for you',
    this.subtitle = '',
    this.iconName = '',
    this.iconUrl = '',
    this.compactRows = false,
  });

  final String slotKey;
  final String title;
  final String subtitle;
  final String iconName;
  final String iconUrl;
  final bool compactRows;

  void _open(BuildContext context, WidgetRef ref, MobileContentPlanItem item) {
    unawaited(
      ref
          .read(mobileAnalyticsClientProvider)
          .track(
            'content_plan_click',
            entityType: item.entityType,
            entityId: item.entityId,
            placement: item.slotKey,
          ),
    );

    switch (item.entityType) {
      case 'learning_resource':
        context.push(
          '/learn-resource?id=${Uri.encodeQueryComponent(item.entityId)}',
        );
        return;
      case 'current_affairs_release':
        context.go('/current-affairs');
        return;
      case 'test_series':
      case 'exam_family':
        context.go('/exams');
        return;
      default:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items =
        ref.watch(mobileContentPlanProvider(slotKey)).value ??
        const <MobileContentPlanItem>[];
    if (items.isEmpty) return const SizedBox.shrink();

    final analytics = ref.read(mobileAnalyticsClientProvider);
    for (final item in items.take(8)) {
      unawaited(
        analytics.trackOnce(
          'content-plan-impression-${item.id}',
          'content_plan_impression',
          entityType: item.entityType,
          entityId: item.entityId,
          placement: item.slotKey,
        ),
      );
    }

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (iconUrl.trim().isNotEmpty)
                Image.network(
                  iconUrl,
                  width: 22,
                  height: 22,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    _iconFor(iconName),
                    size: 22,
                    color: const Color(0xFF10264A),
                  ),
                )
              else if (iconName.trim().isNotEmpty)
                Icon(
                  _iconFor(iconName),
                  size: 22,
                  color: const Color(0xFF10264A),
                ),
              if (iconName.trim().isNotEmpty || iconUrl.trim().isNotEmpty)
                const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF10264A),
                  ),
                ),
              ),
            ],
          ),
          if (subtitle.trim().isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF718096),
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (compactRows)
            for (final item in items.take(8))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CompactPlannedRow(
                  title: item.displayLabel,
                  badge: item.badgeText.trim(),
                  subtitle: _typeLabel(item.entityType),
                  icon: _iconFor(item.entityType),
                  onTap: () => _open(context, ref, item),
                ),
              )
          else
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: items.take(8).length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return SizedBox(
                    width: 220,
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: Color(0xFFE3E9F1)),
                      ),
                      child: InkWell(
                        onTap: () => _open(context, ref, item),
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.badgeText.trim().isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF4D6),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    item.badgeText,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: const Color(0xFF8A5A00),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              Text(
                                item.displayLabel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _typeLabel(item.entityType),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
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
        ],
      ),
    );
  }

  IconData _iconFor(String value) {
    switch (value.trim().toLowerCase()) {
      case 'news':
      case 'current_affairs':
      case 'current_affairs_release':
        return Icons.newspaper_rounded;
      case 'book':
      case 'learning_resource':
      case 'learn':
      case 'school':
        return Icons.menu_book_rounded;
      case 'test_series':
        return Icons.assignment_outlined;
      case 'star':
        return Icons.star_rounded;
      case 'sparkles':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.apps_rounded;
    }
  }

  String _typeLabel(String type) => switch (type) {
    'learning_resource' => 'Learn resource',
    'current_affairs_release' => 'Current Affairs',
    'test_series' => 'Test series',
    'exam_family' => 'Exam category',
    _ => 'Featured',
  };
}

class _CompactPlannedRow extends StatelessWidget {
  const _CompactPlannedRow({
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String badge;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF162B47);
    final theme = Theme.of(context);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7E0D5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2D5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: navy, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge.isNotEmpty)
                      Text(
                        badge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF8A5A00),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF526177),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: navy, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}
