import 'dart:async';

import 'package:flutter/material.dart';

import '../../../promotions/domain/promotion_campaign.dart';

const _ink = Color(0xFF10264A);
const _muted = Color(0xFF5F6F82);
const _navy = Color(0xFF0B3A6F);
const _gold = Color(0xFFFFD36B);
const _softBlue = Color(0xFFEAF4FF);
const _track = Color(0xFFD7DFEA);

/// What the login stage shows: five built-in slides, each a feature the app
/// really has, plus any login campaigns the admin has published.
class LoginFeatureCarousel extends StatefulWidget {
  const LoginFeatureCarousel({
    this.campaigns = const <PromotionCampaign>[],
    this.autoAdvance = true,
    super.key,
  });

  /// Admin-managed login campaigns, appended after the built-in slides.
  final List<PromotionCampaign> campaigns;
  final bool autoAdvance;

  @override
  State<LoginFeatureCarousel> createState() => _LoginFeatureCarouselState();
}

class _LoginFeatureCarouselState extends State<LoginFeatureCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  int get _count => _builtIn.length + widget.campaigns.length;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!widget.autoAdvance) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      _go((_page + 1) % _count);
    });
  }

  void _go(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final height = 268.0 + (scale - 1) * 150;
    final slides = <Widget>[
      for (final slide in _builtIn) slide,
      for (final campaign in widget.campaigns) _CampaignSlide(campaign),
    ];

    return Semantics(
      container: true,
      label: 'What you get with ExamTree',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: height,
            child: Listener(
              onPointerDown: (_) => _timer?.cancel(),
              onPointerUp: (_) => _restartTimer(),
              child: PageView.builder(
                key: const Key('login-carousel'),
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (context, index) => Semantics(
                  container: true,
                  label: 'Slide ${index + 1} of ${slides.length}',
                  child: slides[index],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < slides.length; i++)
                Semantics(
                  button: true,
                  label: 'Show slide ${i + 1}',
                  child: InkResponse(
                    key: Key('login-carousel-dot-$i'),
                    onTap: () => _go(i),
                    radius: 18,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? _gold
                                : Colors.white.withValues(alpha: .4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.illustration,
    required this.title,
    required this.body,
    this.extra,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 0),
      child: Column(
        children: [
          ExcludeSemantics(child: _Decorative(child: illustration)),
          if (extra != null) ...[
            const SizedBox(height: 10),
            ExcludeSemantics(child: _Decorative(child: extra!)),
          ],
          SizedBox(height: extra == null ? 24 : 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 334,
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFD5E1F0),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Illustrations are decorative stand-ins for real screens, so they keep a
/// fixed size instead of following the system text scale.
class _Decorative extends StatelessWidget {
  const _Decorative({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withNoTextScaling(child: child);
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      height: 134,
      padding: padding ?? const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47000000),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({this.factor = 1, this.height = 8, this.color = _track});

  final double factor;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: factor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(
    this.label, {
    this.fg = _navy,
    this.bg = _softBlue,
    this.size = 11,
  });

  final String label;
  final Color fg;
  final Color bg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

final List<Widget> _builtIn = <Widget>[
  _Slide(
    illustration: _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION 12',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .4,
                ),
              ),
              _Chip('PYQ'),
            ],
          ),
          const SizedBox(height: 9),
          const _Bar(factor: .92),
          const SizedBox(height: 9),
          const _Bar(factor: .64),
          const Spacer(),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 26,
                    decoration: BoxDecoration(
                      color: i == 1 ? const Color(0xFFFFF8E1) : null,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: i == 1 ? _gold : const Color(0xFFE4E9F1),
                        width: i == 1 ? 2 : 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    ),
    title: 'Mock tests with detailed solutions',
    body:
        'Full-length, sectional, topic-wise and previous-year mocks, each with a detailed solution.',
  ),
  _Slide(
    illustration: _Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final row in const [
            ('Quant', .78, false),
            ('Reasoning', .64, false),
            ('English', .86, false),
            ('GK', .34, true),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3.5),
              child: Row(
                children: [
                  SizedBox(
                    width: 70,
                    child: Text(
                      row.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        const _Bar(height: 9, color: Color(0xFFE9EDF4)),
                        _Bar(
                          factor: row.$2,
                          height: 9,
                          color: row.$3 ? _gold : const Color(0xFF0B5D96),
                        ),
                      ],
                    ),
                  ),
                  if (row.$3) ...[
                    const SizedBox(width: 8),
                    const _Chip(
                      'REVISE',
                      fg: Color(0xFF7A4B00),
                      bg: Color(0xFFFFE9A8),
                      size: 10,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    ),
    title: 'Know what to revise next',
    body:
        'Section-wise results show your weak areas, so every study hour counts.',
  ),
  _Slide(
    illustration: SizedBox(
      width: 268,
      height: 134,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            right: 12,
            top: 22,
            bottom: -8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x47000000),
                    blurRadius: 30,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: const Color(0xFFE1EFFF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.flag_outlined, size: 16, color: _navy),
                          SizedBox(width: 8),
                          Text(
                            'NATIONAL · TODAY',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(14, 12, 14, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Bar(factor: .88, height: 9, color: _ink),
                          SizedBox(height: 8),
                          _Bar(factor: .96, height: 7),
                          SizedBox(height: 8),
                          _Bar(factor: .7, height: 7),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    title: 'Today’s current affairs, ready to read',
    body:
        'Short daily stories with key points and a quiz, in English, Hindi and Punjabi.',
  ),
  _Slide(
    illustration: _Card(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final row in const [
            ('EN', 'Mock tests', true),
            ('हि', 'मॉक टेस्ट', false),
            ('ਪੰ', 'ਮੌਕ ਟੈਸਟ', false),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: row.$3 ? _navy : _softBlue,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      row.$1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: row.$3 ? Colors.white : _navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    row.$2,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
    extra: Wrap(
      spacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (final label in const ['SSC', 'Banking', 'Railways', 'Punjab'])
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    ),
    title: 'Your language, your exam',
    body:
        'Study in English, हिन्दी or ਪੰਜਾਬੀ, for SSC, Banking, Railways and Punjab exams.',
  ),
  _Slide(
    illustration: _Card(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final factor in const [1.0, .7, .82])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    size: 18,
                    color: _navy,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _Bar(factor: factor)),
                  const SizedBox(width: 10),
                  const _Chip(
                    'SAVED',
                    fg: Color(0xFF0B5D4B),
                    bg: Color(0xFFDDF3E9),
                    size: 10,
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
    title: 'Save it, read it offline',
    body:
        'Bookmark tricky questions and keep them on your phone, even without a network.',
  ),
];

class _CampaignSlide extends StatelessWidget {
  const _CampaignSlide(this.campaign);

  final PromotionCampaign campaign;

  @override
  Widget build(BuildContext context) {
    return _Slide(
      illustration: const _Card(
        child: Center(
          child: Icon(Icons.auto_awesome_rounded, size: 44, color: _navy),
        ),
      ),
      title: campaign.title,
      body: campaign.subtitle,
    );
  }
}
