import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../bookmarks/presentation/providers/bookmark_providers.dart';
import '../../companion/presentation/providers/daily_companion_providers.dart';
import '../../exam_preferences/domain/exam_preferences.dart';
import '../../exam_preferences/presentation/providers/exam_preferences_providers.dart';
import '../../exams/presentation/providers/exam_catalog_providers.dart';
import '../../home/presentation/mobile_test_series_detail_screen.dart';
import '../../preferences/domain/question_language.dart';
import '../../preferences/presentation/providers/question_language_providers.dart';
import '../../preferences/presentation/app_language_picker.dart';
import '../../preferences/presentation/providers/app_language_providers.dart';
import '../../results/presentation/providers/result_providers.dart';
import '../../store/domain/series_purchase.dart';
import '../../store/presentation/providers/store_providers.dart';
import '../../store/presentation/store_screen.dart' show formatStoreMoney;

const _navy = Color(0xFF0F2147);
const _page = Color(0xFFF8F9FB);
const _line = Color(0xFFE8ECF2);
const _muted = Color(0xFF64748B);
const _title = TextStyle(color: _navy, fontSize: 14, fontWeight: FontWeight.w700);
const _shadow = [BoxShadow(color: Color(0x0A0F2147), blurRadius: 10, offset: Offset(0, 2))];

/// Count consecutive local test dates. Use UTC midnights for calendar math
/// so short and long daylight-saving days count once.
int testDayStreak(Iterable<DateTime> attempts, DateTime now) {
  DateTime day(DateTime timestamp) {
    final local = timestamp.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }
  final dates = attempts.map(day).toSet();
  var cursor = day(now);
  const one = Duration(days: 1);
  if (!dates.contains(cursor)) cursor = cursor.subtract(one);
  var total = 0;
  while (dates.contains(cursor)) {
    total++;
    cursor = cursor.subtract(one);
  }
  return total;
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateChangesProvider).value;
    final display = user?.displayName?.trim() ?? '';
    final fallback = user?.email?.split('@').first.trim() ?? '';
    final name = display.isNotEmpty ? display : fallback.isNotEmpty ? fallback : context.l10n.homeStudent;
    final snapshot = ref.watch(examPreferenceSnapshotProvider).value;
    final exams = snapshot?.selectedExams ?? const <SelectableExamTarget>[];
    final results = ref.watch(userResultsProvider).value;
    final streak = results == null ? null :
        testDayStreak(results.map((r) => r.calculatedAt), DateTime.now());
    final average = results == null || results.isEmpty ? null :
        (results.fold<double>(0, (sum, r) => sum + r.percentageScore) / results.length).round();
    final saved = ref.watch(questionBookmarksProvider).value?.length;
    final revision = ref.watch(dailyCompanionSnapshotProvider).value?.items.length;
    final language = ref.watch(appLanguageProvider).value ?? QuestionLanguage.english;
    final questionLanguage = ref.watch(questionLanguageProvider).value ?? QuestionLanguage.english;
    final l = context.l10n;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    final localized = Localizations.localeOf(context).languageCode;
    String tr(String en, String hi, String pa) => switch (localized) {
      'hi' => hi, 'pa' => pa, _ => en,
    };
    void showEditor(Widget body) {
      showModalBottomSheet<void>(
        context: context, isScrollControlled: true, useSafeArea: true,
        useRootNavigator: true,
        backgroundColor: Colors.white, showDragHandle: true,
        builder: (sheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
          child: body,
        ),
      );
    }

    final cards = [
      _Shortcut(tr('My Packs', 'मेरे पैक', 'ਮੇਰੇ ਪੈਕ'), l.mySeriesMyTestSeries,
          Icons.workspace_premium_outlined, const Color(0xFFD97706), const Color(0xFFFEF7E0),
          () => showEditor(const _PackPicker())),
      _Shortcut(tr('Target Exams', 'लक्षित परीक्षाएँ', 'ਟੀਚਾ ਪ੍ਰੀਖਿਆਵਾਂ'),
          snapshot == null ? l.myExamsMyExams : '${exams.length} ${tr("selected","चयनित","ਚੁਣੀਆਂ")}',
          Icons.track_changes_rounded, const Color(0xFF2563EB), const Color(0xFFEEF5FF),
          () {
            if (snapshot == null || snapshot.catalogue.exams.isEmpty) {
              context.push('/my-exams');
            } else {
              showEditor(_Targets(snapshot));
            }
          }),
      _Shortcut(tr('Saved Items', 'सहेजे गए', 'ਸੰਭਾਲੇ ਹੋਏ'),
          saved == null ? l.profileBookmarks : '$saved ${tr("questions","प्रश्न","ਸਵਾਲ")}',
          Icons.bookmark_border_rounded, const Color(0xFF9333EA), const Color(0xFFF5EEFF),
          () => context.push('/profile-bookmarks')),
      _Shortcut(tr('Downloads', 'डाउनलोड', 'ਡਾਊਨਲੋਡ'),
          revision == null ? tr('Offline library', 'ऑफ़लाइन', 'ਆਫ਼ਲਾਈਨ') : '$revision ${tr("for revision","दोहराने के लिए","ਦੁਹਰਾਉਣ ਲਈ")}',
          Icons.file_download_outlined, const Color(0xFF059669), const Color(0xFFECFDF5),
          () => context.push('/profile-downloads')),
    ];

    return Material(color: _page, child: RefreshIndicator(
      onRefresh: () async {
        ref..invalidate(examPreferenceSnapshotProvider)
           ..invalidate(storeProductsProvider)
           ..invalidate(questionBookmarksProvider)
           ..invalidate(dailyCompanionSnapshotProvider)
           ..invalidate(userResultsProvider);
        try {
          await ref.read(userResultsProvider.future);
        } catch (_) {
          // Keep the account controls usable offline.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Semantics(
                label: l.profileEditProfile, button: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => showEditor(_EditName(display)),
                  child: Stack(children: [
                    Container(
                      width: 84, height: 84, padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(shape: BoxShape.circle,
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Color(0xFFFDE68A), Color(0xFFF5C542), Color(0xFFE5A924)]),
                        boxShadow: [BoxShadow(color: Color(0x38F59E0B), blurRadius: 12, offset: Offset(0, 4))]),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xCCFEF3C7), width: 2),
                          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [Color(0xFFFCD34D), Color(0xFFEAB308)])),
                        child: FittedBox(child: Text(name.characters.first.toUpperCase(),
                          style: _title.copyWith(fontSize: 34, color: const Color(0xFF6B4605)))),
                      ),
                    ),
                    Positioned(bottom: 0, right: 0, child: Container(
                      height: 28, width: 28,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: _navy,
                        border: Border.all(color: _page, width: 2.5)),
                      child: const Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                    )),
                  ]),
                ),
              )),
              const SizedBox(height: 12),
              Text(name, textAlign: TextAlign.center,
                style: _title.copyWith(fontSize: 22, letterSpacing: -.55)),
              const SizedBox(height: 4),
              Text(exams.isEmpty ? l.myExamsMyExams : exams.take(3).map((e) => e.name).join(' · '),
                textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF5B6880),
                  fontSize: 13.5, fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),
              Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                for (final (icon, color, text, route) in [
                  (Icons.local_fire_department_outlined, Colors.deepOrange, '${streak ?? "—"} ${tr("Streak","दिन","ਦਿਨ")}', '/profile-progress'),
                  (Icons.track_changes, Colors.green, '${average == null ? "—" : "$average%"} ${tr("Avg","औसत","ਔਸਤ")}', '/profile-progress'),
                  (Icons.assignment_outlined, Colors.blue, '${results?.length ?? "—"} ${l.homeTests}', '/results'),
                ])
                  ActionChip(
                    onPressed: () {
                      if (route == '/results') { context.go(route); } else { context.push(route); }
                    },
                    labelPadding: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                    visualDensity: VisualDensity.compact, backgroundColor: Colors.white,
                    side: const BorderSide(color: _line), shape: const StadiumBorder(),
                    label: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(icon, size: 14, color: color),
                      const SizedBox(width: 4),
                      Flexible(child: Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: _navy, fontSize: 12,
                        fontWeight: FontWeight.w600))),
                    ]),
                  ),
              ]),
              const SizedBox(height: 16),
              const _Offer(),
              const SizedBox(height: 20),
              LayoutBuilder(builder: (_, constraints) {
                if (large || constraints.maxWidth < 316) {
                  return Column(children: [for (final card in cards)
                    Padding(padding: const EdgeInsets.only(bottom: 10), child: card)]);
                }
                return Column(children: [
                  for (final i in [0, 2]) ...[
                    if (i != 0) const SizedBox(height: 12),
                    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Expanded(child: cards[i]), const SizedBox(width: 12), Expanded(child: cards[i+1])])),
                  ],
                ]);
              }),
              const SizedBox(height: 20),
              Text(l.profileSettings, style: _title.copyWith(fontSize: 16)),
              const SizedBox(height: 10),
              _Panel(Column(children: [
                ListTile(
                  key: const Key('profile-app-language'),
                  leading: _tone(Icons.language, const Color(0xFF0D9488), const Color(0xFFEBF9F7)),
                  title: Text(l.appLanguage, style: _title),
                  subtitle: large ? Text(language.label) : null,
                  trailing: large ? const Icon(Icons.expand_more) : Container(
                    decoration: BoxDecoration(color: _page, border: Border.all(color: _line),
                      borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(language.label, style: _title.copyWith(fontSize: 13)),
                      const Icon(Icons.expand_more, size: 17),
                    ]),
                  ),
                  onTap: () => showAppLanguagePicker(context, ref),
                ),
                const Divider(height: 1, color: _line),
                ListTile(
                  key: const Key('profile-question-language'),
                  leading: _tone(Icons.translate, const Color(0xFF2563EB), const Color(0xFFEEF5FF)),
                  title: Text(context.l10n.questionLanguage, style: _title),
                  subtitle: Text(questionLanguage.label),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () async {
                    final selected = await showModalBottomSheet<QuestionLanguage>(
                      context: context, showDragHandle: true,
                      builder: (sheet) => SafeArea(child: ListView(shrinkWrap: true, children: [
                        for (final item in QuestionLanguage.values)
                          ListTile(title: Text(item.label),
                            trailing: item == questionLanguage ? const Icon(Icons.check) : null,
                            onTap: () => Navigator.pop(sheet, item)),
                      ])),
                    );
                    if (!context.mounted || selected == null || selected == questionLanguage) return;
                    try {
                      await setQuestionLanguage(ref, selected);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.l10n.profileUnableToSaveTheQuestion)));
                      }
                    }
                  },
                ),
                const Divider(height: 1, color: _line),
                _Reminder(tr('Daily reminder', 'दैनिक रिमाइंडर', 'ਰੋਜ਼ਾਨਾ ਯਾਦ ਦਹਾਨੀ')),
                const Divider(height: 1, color: _line),
                ListTile(
                  leading: _tone(Icons.help_outline, const Color(0xFF475569), const Color(0xFFF1F5F9)),
                  title: Text(l.profileHelpSupport, style: _title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/profile-help'),
                ),
              ])),
              const SizedBox(height: 8),
              Wrap(alignment: WrapAlignment.center, children: [
                TextButton(key: const Key('profile-privacy-account'),
                  onPressed: () => context.push('/account'), child: Text(context.l10n.profilePrivacy)),
                TextButton(onPressed: () => context.push('/profile-settings'), child: Text(l.profileAccount)),
                TextButton(onPressed: () => context.push('/profile-coupons'), child: Text(l.profileCouponsOffers)),
              ]),
              Center(child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: const StadiumBorder(), foregroundColor: const Color(0xFFDC2626),
                  backgroundColor: const Color(0xFFFFF5F5),
                  side: const BorderSide(color: Color(0xFFFECACA)),
                  padding: const EdgeInsets.symmetric(horizontal: 28)),
                onPressed: () => ref.read(authControllerProvider).signOut(),
                child: Text(l.profileSignOut),
              )),
              const SizedBox(height: 8),
              const Text('v' + String.fromEnvironment('APP_VERSION', defaultValue: '1.0.1'),
                textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: _muted)),
            ]),
          )),
        ],
      ),
    ));
  }
}

Widget _tone(IconData icon, Color ink, Color bg) => Container(
  width: 36, height: 36,
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12),
    border: Border.all(color: ink.withValues(alpha: .14))),
  child: Icon(icon, color: ink, size: 20),
);

class _Panel extends StatelessWidget {
  const _Panel(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: _shadow),
    child: Material(color: Colors.white, clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _line)), child: child),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.title, this.detail, this.icon, this.ink, this.bg, this.open);
  final String title, detail;
  final IconData icon;
  final Color ink, bg;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => _Panel(InkWell(
    onTap: open, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Row(children: [
        _tone(icon, ink, bg), const SizedBox(width: 8),
        Expanded(child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: _title),
            const SizedBox(height: 2),
            Text(detail, style: const TextStyle(fontSize: 11.5, color: _muted)),
          ])),
        const Icon(Icons.chevron_right, color: _muted, size: 16),
      ]),
    ),
  ));
}

class _Offer extends ConsumerWidget {
  const _Offer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final offer = ref.watch(storeProductsProvider).value?.where((p) =>
      p.testCount > 0 && !(p.saleStartAt?.isAfter(now) ?? false) &&
      !(p.saleEndAt?.isBefore(now) ?? false)).firstOrNull;
    final cta = FilledButton(
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFCD34D),
        foregroundColor: _navy, padding: const EdgeInsets.symmetric(horizontal: 14)),
      onPressed: () => context.push('/store'),
      child: Text(offer == null ? context.l10n.homeSeeAll :
        '${formatStoreMoney(offer.salePriceMinor, offer.currency)}'),
    );
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.2 ||
        MediaQuery.sizeOf(context).width < 360;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF0F234B), Color(0xFF132B5C), Color(0xFF0B1A3A)]),
        boxShadow: const [BoxShadow(color: Color(0x290F2147), blurRadius: 18, offset: Offset(0,6))]),
      child: Stack(children: [
        const Positioned(right: -20, bottom: -4, child: CustomPaint(
          size: Size(192, 112), painter: _Parliament())),
        Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(20)),
              child: Text(offer?.title.toLowerCase().contains('pro pass') == true ? 'PRO PASS' : 'TEST SERIES',
                style: _title.copyWith(fontSize: 10, letterSpacing: .6))),
            const SizedBox(height: 8),
            Text(offer?.title ?? context.l10n.homeFeaturedSeries,
              style: _title.copyWith(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 3),
            Text(offer == null ? context.l10n.homeStore : '${offer.testCount} ${context.l10n.homeTests}',
              style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 12)),
            if (stacked) cta,
          ])),
          if (!stacked) ...[const SizedBox(width: 8), Flexible(child: Align(alignment: Alignment.centerRight, child: cta))],
        ])),
      ]),
    );
  }
}

class _Parliament extends CustomPainter {
  const _Parliament();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4
      ..color = const Color(0x3393C5FD);
    canvas.scale(size.width / 240, size.height / 130);
    canvas.drawPath(Path()
      ..moveTo(126, 28)..lineTo(126, 10)..lineTo(143, 15)..lineTo(126, 20)
      ..moveTo(74,54)..cubicTo(74,31,96,24,126,24)..cubicTo(156,24,178,31,178,54)
      ..moveTo(112,124)..lineTo(112,102)..cubicTo(112,95,118,90,126,90)
      ..cubicTo(134,90,140,95,140,102)..lineTo(140,124)
      ..moveTo(16,124)..lineTo(230,124), pen);
    canvas.drawOval(const Rect.fromLTRB(24,41,228,71), pen);
    canvas.drawOval(const Rect.fromLTRB(24,51,228,77), pen);
    for (final p in const [Offset(30,62),Offset(54,69),Offset(80,73),Offset(106,75),
        Offset(132,75),Offset(158,74),Offset(184,71),Offset(210,65)]) {
      canvas.drawLine(p, Offset(p.dx,124), pen);
    }
  }

  @override
  bool shouldRepaint(_Parliament oldDelegate) => false;
}

class _Reminder extends ConsumerStatefulWidget {
  const _Reminder(this.label);
  final String label;
  @override
  ConsumerState<_Reminder> createState() => _ReminderState();
}

class _ReminderState extends ConsumerState<_Reminder> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateChangesProvider).value?.uid;
    final settings = ref.watch(dailyCompanionSnapshotProvider).value?.settings;
    final time = settings == null ? null :
        TimeOfDay(hour: settings.reminderHour, minute: settings.reminderMinute).format(context);
    return ListTile(
      leading: _tone(Icons.notifications_none, const Color(0xFF4F46E5), const Color(0xFFEEF2FF)),
      title: Text(time == null ? widget.label : '${widget.label} · $time', style: _title),
      onTap: () => context.push('/daily'),
      trailing: Switch(
        activeTrackColor: _navy,
        value: settings?.reminderEnabled ?? false,
        onChanged: busy || settings == null || uid == null ? null : (enabled) async {
          setState(() => busy = true);
          try {
            final ready = await ref.read(dailyCompanionControllerProvider).saveSettings(
              userId: uid, settings: settings.copyWith(reminderEnabled: enabled));
            if (!mounted) return;
            ref.invalidate(dailyCompanionSnapshotProvider);
            if (!ready && enabled && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Allow notifications to enable reminders.')));
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not save reminder. Try again.')));
            }
          } finally {
            if (mounted) setState(() => busy = false);
          }
        },
      ),
    );
  }
}

class _EditName extends ConsumerStatefulWidget {
  const _EditName(this.initial);
  final String initial;
  @override
  ConsumerState<_EditName> createState() => _EditNameState();
}

class _EditNameState extends ConsumerState<_EditName> {
  late String draft = widget.initial;
  bool saving = false;
  bool failed = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(context.l10n.profileEditProfile, style: _title.copyWith(fontSize: 18)),
      const SizedBox(height: 18),
      TextFormField(
        autofocus: true, initialValue: widget.initial, enabled: !saving,
        decoration: InputDecoration(labelText: 'Display name',
          errorText: failed ? context.l10n.auxUnableToUpdateYourProfile : null),
        onChanged: (value) => setState(() { draft = value; failed = false; }),
      ),
      const SizedBox(height: 16),
      _Buttons(saving, draft.trim().characters.length < 2 ? null : () async {
        setState(() => saving = true);
        try {
          final user = ref.read(firebaseAuthProvider).currentUser;
          if (user == null) throw StateError('Signed out');
          await user.updateDisplayName(draft.trim());
          await user.reload();
          if (!context.mounted) return;
          ref.invalidate(authStateChangesProvider);
          Navigator.pop(context);
        } catch (_) {
          if (mounted) setState(() { saving = false; failed = true; });
        }
      }),
    ]),
  );
}

class _Buttons extends StatelessWidget {
  const _Buttons(this.busy, this.save);
  final bool busy;
  final VoidCallback? save;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: OutlinedButton(
      onPressed: busy ? null : () => Navigator.pop(context),
      child: Text(MaterialLocalizations.of(context).cancelButtonLabel))),
    const SizedBox(width: 10),
    Expanded(child: FilledButton(
      style: FilledButton.styleFrom(backgroundColor: _navy),
      onPressed: busy ? null : save, child: Text(busy ? '…' : 'Save'))),
  ]);
}

class _Targets extends ConsumerStatefulWidget {
  const _Targets(this.snapshot);
  final ExamPreferenceSnapshot snapshot;
  @override
  ConsumerState<_Targets> createState() => _TargetsState();
}

class _TargetsState extends ConsumerState<_Targets> {
  late final ids = widget.snapshot.selectedExams.map((e) => e.id).toSet();
  bool busy = false;
  bool failed = false;

  @override
  Widget build(BuildContext context) {
    final catalogue = widget.snapshot.catalogue;
    final max = catalogue.maxSelectedExams > 0 ? catalogue.maxSelectedExams :
        widget.snapshot.preferences.maxSelectedExams;
    return SafeArea(child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .65,
      child: Padding(padding: const EdgeInsets.fromLTRB(16,0,16,12),
        child: Column(children: [
          Text('${context.l10n.myExamsMyExams} · ${ids.length}/$max',
            style: _title.copyWith(fontSize: 18)),
          const SizedBox(height: 12),
          Expanded(child: SingleChildScrollView(child: LayoutBuilder(builder: (context, box) {
            final single = box.maxWidth < 312 || MediaQuery.textScalerOf(context).scale(1) > 1.3;
            return Wrap(spacing: 8, runSpacing: 8, children: [
              for (final exam in catalogue.exams)
                SizedBox(width: single ? box.maxWidth : (box.maxWidth - 8) / 2,
                  child: CheckboxListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: ids.contains(exam.id) ? _navy : _line)),
                    activeColor: _navy, contentPadding: const EdgeInsets.only(left: 10),
                    title: Text(exam.name, style: _title.copyWith(fontSize: 13)),
                    value: ids.contains(exam.id),
                    onChanged: busy || (ids.contains(exam.id) ? ids.length == 1 : ids.length >= max)
                        ? null : (v) => setState(() {
                          if (v == true) { ids.add(exam.id); } else { ids.remove(exam.id); }
                        }),
                  )),
            ]);
          }))),
          if (failed) const Text('Could not save exams. Please try again.'),
          const SizedBox(height: 12),
          _Buttons(busy, ids.isEmpty || ids.length > max ? null : () async {
            setState(() => busy = true);
            try {
              await ref.read(examPreferencesRepositoryProvider).savePreferences(ids.toList());
              if (!context.mounted) return;
              ref.invalidate(examPreferenceSnapshotProvider);
              Navigator.pop(context);
            } catch (_) {
              if (mounted) setState(() { busy = false; failed = true; });
            }
          }),
        ]),
      ),
    ));
  }
}

class _PackPicker extends ConsumerWidget {
  const _PackPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(examCatalogProvider);
    return SafeArea(child: SizedBox(height: MediaQuery.sizeOf(context).height * .6,
      child: Column(children: [
        Text(context.l10n.mySeriesMyTestSeries, style: _title.copyWith(fontSize: 18)),
        Expanded(child: catalogue.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: TextButton(
            onPressed: () => ref.invalidate(examCatalogProvider), child: const Text('Retry'))),
          data: (data) => ListView(children: [
            if (data.series.isEmpty) const Center(child: Text('No series available.')),
            for (final series in data.series)
              ListTile(title: Text(series.name), trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final id = Uri.encodeQueryComponent(series.id);
                  try {
                    final body = await ref.refresh(mobileTestSeriesDetailProvider(series.id).future);
                    if (!context.mounted) return;
                    final access = SeriesCommerceState.fromBody(body);
                    final owned = access.entitledPremiumTestCount > 0 ||
                        (access.hasFullAccess && access.premiumTestCount > 0);
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push(owned ? '/my-test-series?seriesId=$id' : '/test-series?id=$id');
                  } catch (_) {
                    if (!context.mounted) return;
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push('/test-series?id=$id');
                  }
                }),
          ]),
        )),
      ]),
    ));
  }
}
