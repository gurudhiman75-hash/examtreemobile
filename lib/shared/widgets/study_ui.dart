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
      {super.key, this.dark = false, this.gold = false});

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
            Icon(Icons.arrow_forward_rounded, size: 18,
              color: dark ? Colors.white : studyMuted),
          ]),
          const SizedBox(height: 10),
          Text(title, style: studyTitle.copyWith(fontSize: 15,
            color: dark ? Colors.white : studyNavy)),
          const SizedBox(height: 4),
          Text(detail, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: dark ? Colors.white70 : const Color(0xFF475569))),
        ]),
      ),
    ),
  );
}
