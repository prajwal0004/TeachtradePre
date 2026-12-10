import 'package:flutter/material.dart';

import '../models/onboarding_model.dart';
import '../viewmodels/onboarding_viewmodel.dart';
import '../widgets/widgets.dart';

/// All illustrations are drawn on this canvas and scaled down on small screens.
const double _kCanvasWidth = 344;
const double _kCanvasHeight = 236;

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onFinished});

  /// Called when the user taps "Skip" or "Get Started".
  /// app.dart decides where to go next.
  final VoidCallback onFinished;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final OnboardingViewModel _viewModel = OnboardingViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onPrimaryPressed() {
    if (_viewModel.isLastPage) {
      widget.onFinished();
    } else {
      _viewModel.nextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        // Android back button steps back through the slides first.
        return PopScope(
          canPop: _viewModel.isFirstPage,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _viewModel.previousPage();
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  _Header(
                    visible: _viewModel.currentPage.showHeader,
                    onSkip: widget.onFinished,
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _viewModel.pageController,
                      itemCount: _viewModel.pages.length,
                      onPageChanged: _viewModel.onPageChanged,
                      itemBuilder: (context, index) =>
                          _OnboardingSlide(model: _viewModel.pages[index]),
                    ),
                  ),
                  _PageIndicator(
                    count: _viewModel.pages.length,
                    index: _viewModel.currentIndex,
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FilledButton(
                      onPressed: _onPrimaryPressed,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _viewModel.currentPage.buttonLabel,
                          key: ValueKey(_viewModel.currentPage.buttonLabel),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Header, slide and page indicator

class _Header extends StatelessWidget {
  const _Header({required this.visible, required this.onSkip});

  final bool visible;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Fixed height so the layout doesn't jump when the header fades out.
    return SizedBox(
      height: 72,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: IgnorePointer(
          ignoring: !visible,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const TeachTradeLogo(size: 34),
                const SizedBox(width: 10),
                Text(
                  'Teach Trade',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: scheme.onSurface,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onSurfaceVariant,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.model});

  final OnboardingModel model;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Shrinks the illustration on short or narrow screens instead of
        // overflowing.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: _kCanvasWidth,
              height: _kCanvasHeight,
              child: _buildIllustration(model.illustration),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Text(
                model.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                model.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIllustration(OnboardingIllustration kind) => switch (kind) {
    OnboardingIllustration.tradeCards => const _TradeCardsIllustration(),
    OnboardingIllustration.ledger => const _LedgerIllustration(),
    OnboardingIllustration.learning => const _LearningIllustration(),
  };
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 9,
          height: 9,
          decoration: BoxDecoration(
            color: active ? scheme.primary : scheme.outline,
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}

// Slide 1: "Trade skills, not cash."

class _TradeCardsIllustration extends StatelessWidget {
  const _TradeCardsIllustration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Soft disc behind the cards.
        Positioned(
          left: 62,
          top: 8,
          child: _Disc(diameter: 220, color: scheme.surfaceContainer),
        ),
        Positioned(
          left: 0,
          top: 12,
          child: _SkillCard(
            label: 'Design',
            icon: Icons.circle_outlined,
            iconColor: scheme.primary,
            iconBackground: scheme.surfaceContainer,
            barColor: scheme.surfaceContainerHigh,
          ),
        ),
        Positioned(
          left: 204,
          top: 60,
          child: _SkillCard(
            label: 'Code',
            icon: Icons.diamond_outlined,
            iconColor: scheme.onPrimary,
            iconBackground: scheme.primary,
            barColor: scheme.primaryContainer,
          ),
        ),
        // Swap badge between the cards.
        Positioned(
          left: 142,
          top: 88,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primaryContainer,
              border: Border.all(
                color: scheme.surfaceContainerLowest,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.swap_horiz_rounded,
              size: 26,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.barColor,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppCard(
      width: 140,
      height: 164,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '1 hr',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 36,
            height: 7,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// Slide 2: "Every hour is tracked."

class _LedgerIllustration extends StatelessWidget {
  const _LedgerIllustration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer thin ring.
        Container(
          width: 224,
          height: 224,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant),
          ),
        ),
        // Dashed ring.
        CustomPaint(
          size: const Size.square(192),
          painter: _DashedCirclePainter(
            color: scheme.outline.withValues(alpha: 0.8),
          ),
        ),
        // Inner white disc.
        AppCard(
          width: 150,
          height: 150,
          shape: BoxShape.circle,
          shadowAlpha: 0.05,
          shadowBlur: 24,
          shadowOffsetY: 8,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.secondaryContainer,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 28,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  '1 hr = 1 hr',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  static const double _strokeWidth = 1;
  static const double _dashLength = 3;
  static const double _gapLength = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    final path = Path()
      ..addOval((Offset.zero & size).deflate(_strokeWidth / 2));

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + _dashLength),
          paint,
        );
        distance += _dashLength + _gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

// Slide 3: "Learn at your own pace."

class _LearningIllustration extends StatelessWidget {
  const _LearningIllustration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 60,
          top: 6,
          child: _Disc(diameter: 224, color: scheme.surfaceContainer),
        ),
        // Faint decorative ring, top-left of the disc.
        Positioned(
          left: 67,
          top: 13,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant),
            ),
          ),
        ),
        // Video card.
        Positioned(
          left: 92,
          top: 59,
          child: AppCard(
            width: 160,
            height: 118,
            padding: const EdgeInsets.all(14),
            radius: 14,
            shadowAlpha: 0.05,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 50,
                      height: 7,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.tertiaryContainer,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary,
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 24,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                // Progress bar.
                Container(
                  height: 6,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 0.66,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primaryFixedDim,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Credits badge overlapping the card's bottom-right corner.
        Positioned(
          left: 205,
          top: 174,
          child: Container(
            width: 62,
            height: 62,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primaryContainer,
              border: Border.all(
                color: scheme.surfaceContainerLowest,
                width: 3,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.secondary,
              ),
              child: Icon(Icons.toll, size: 22, color: scheme.onSecondary),
            ),
          ),
        ),
      ],
    );
  }
}

// Shared bits

class _Disc extends StatelessWidget {
  const _Disc({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
