import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/preferences/presentation/app_language_picker.dart';
import 'package:flutter/material.dart';

const studyNavy = Color(0xFF0F2147);
const studyAmber = Color(0xFFFCD34D);
const studyLine = Color(0xFFE5E9F0);
const studyMuted = Color(0xFF64748B);
const studyTitle = TextStyle(
  color: studyNavy, fontWeight: FontWeight.w800, fontSize: 17, letterSpacing: -.35,
);

class StudyTabs extends StatelessWidget {
  const StudyTabs(this.labels, this.index, this.select, {super.key});

  final List<String> labels;
  final int index;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: [
      for (var i = 0; i < labels.length; i++)
        Padding(
          padding: const EdgeInsets.only(right: 7),
          child: ChoiceChip(
            label: Text(labels[i]),
            selected: index == i,
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: studyNavy,
            shape: const StadiumBorder(),
            side: BorderSide(color: index == i ? studyNavy : studyLine),
            labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(color: index == i ? Colors.white : studyNavy,
                fontWeight: FontWeight.w700, fontSize: 13),
            onSelected: (_) => select(i),
          ),
        ),
    ]),
  );
}

class StudyPair extends StatelessWidget {
  const StudyPair(this.first, this.second, {super.key, this.ratio = 1});
  final Widget first;
  final Widget second;
  final int ratio;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    if (box.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 10), second]);
    }
    return IntrinsicHeight(child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: ratio, child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    ));
  });
}

class StudyAction extends StatelessWidget {
  const StudyAction(this.title, this.detail, this.icon, this.onTap,
      {super.key, this.dark = false, this.gold = false, this.cta});
  final String? cta;

  final String title;
  final String detail;
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;
  final bool gold;

  @override
  Widget build(BuildContext context) => Material(
    color: dark ? studyNavy : gold ? const Color(0xFFFFF6DB) : Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: dark ? studyNavy : gold ? studyAmber : studyLine)),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: dark ? studyAmber : studyNavy),
            if (cta == null) Icon(Icons.arrow_forward_rounded, size: 18,
              color: dark ? Colors.white : studyMuted),
          ]),
          const SizedBox(height: 10),
          Text(title, style: studyTitle.copyWith(fontSize: 15,
            color: dark ? Colors.white : studyNavy)),
          const SizedBox(height: 4),
          Text(detail, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: dark ? Colors.white70 : const Color(0xFF475569))),
          if (cta != null) ...[
            const SizedBox(height: 12),
            Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: dark ? studyAmber : studyNavy,
                borderRadius: BorderRadius.circular(20)),
              child: Text(cta!, textAlign: TextAlign.center, style: studyTitle.copyWith(
                color: dark ? studyNavy : Colors.white, fontSize: 12))),
          ],
        ]),
      ),
    ),
  );
}

class Parliament extends CustomPainter {
  const Parliament();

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
  bool shouldRepaint(Parliament oldDelegate) => false;
}


class StudyLanguage extends ConsumerWidget {
  const StudyLanguage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    style: TextButton.styleFrom(
      backgroundColor: Colors.white, foregroundColor: studyNavy,
      side: const BorderSide(color: studyLine), minimumSize: const Size(56,32),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    ),
    onPressed: () => showAppLanguagePicker(context, ref),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(Localizations.localeOf(context).languageCode.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      const Icon(Icons.expand_more, size: 15, color: studyMuted),
    ]),
  );
}

class StudyHero extends StatelessWidget {
  const StudyHero({super.key, required this.label, required this.title, required this.progress,
    required this.detail, required this.action, required this.open, this.compact = false,
    this.buttonKey});
  final String label, title, detail, action;
  final double progress;
  final VoidCallback open;
  final bool compact;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final bar = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('$detail · ${(progress * 100).round()}%',
        style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11.5, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: progress, minHeight: 6,
        color: studyAmber, backgroundColor: Colors.white24, borderRadius: BorderRadius.circular(4)),
    ]);
    final button = FilledButton.icon(
      key: buttonKey, onPressed: open,
      style: FilledButton.styleFrom(backgroundColor: studyAmber, foregroundColor: studyNavy,
        minimumSize: const Size(72, 34), padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
      icon: const Icon(Icons.play_arrow_rounded, size: 16), label: Text(action),
    );
    return Container(
      clipBehavior: Clip.antiAlias, constraints: const BoxConstraints(minHeight: 154),
      decoration: BoxDecoration(color: studyNavy, borderRadius: BorderRadius.circular(20)),
      child: Stack(children: [
        const Positioned(right: -24, bottom: 0, child: CustomPaint(size: Size(160,96), painter: Parliament())),
        Padding(padding: const EdgeInsets.fromLTRB(16,16,16,10), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(6)),
              child: Text(label.toUpperCase(), style: const TextStyle(color: Color(0xFFDBEAFE),
                fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .7))),
            const SizedBox(height: 8),
            Text(title, style: studyTitle.copyWith(color: Colors.white, fontSize: compact ? 16 : 18,
              fontWeight: FontWeight.w700, height: 1.32)),
            const SizedBox(height: 12),
            if (compact || MediaQuery.textScalerOf(context).scale(1) > 1.2) ...[
              bar, const SizedBox(height: 6), button,
            ] else Row(children: [Expanded(child: bar), const SizedBox(width: 12), button]),
          ],
        )),
      ]),
    );
  }
}
