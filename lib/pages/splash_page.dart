import 'package:flutter/material.dart';

import '../models/splash_model.dart';
import '../viewmodels/splash_viewmodel.dart';
import '../widgets/widgets.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.onFinished});

  /// Called once the splash has finished. app.dart decides where to go next.
  final VoidCallback onFinished;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final SplashViewModel _viewModel = SplashViewModel();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _viewModel.initialize();
    if (!mounted) return;
    widget.onFinished();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final model = _viewModel.model;

    return Scaffold(
      body: Stack(
        children: [
          // Soft mint glow behind the logo.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.4),
                  radius: 0.85,
                  colors: [
                    scheme.primaryContainer.withValues(alpha: 0.18),
                    scheme.primaryContainer.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 16, 0, 0),
                    child: _StatusPill(),
                  ),
                ),
                const Spacer(flex: 5),
                _FadeScaleIn(child: _Brand(model: model)),
                const SizedBox(height: 36),
                ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) =>
                      _LoadingIndicator(viewModel: _viewModel),
                ),
                const Spacer(flex: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _FooterBadge(text: model.footerBadge),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Splash widgets
// -----------------------------------------------------------------------------

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.secondary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

/// One-time fade and gentle scale-in for the brand block.
class _FadeScaleIn extends StatelessWidget {
  const _FadeScaleIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.model});

  final SplashModel model;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TeachTradeLogo(size: 124, detailed: true),
        const SizedBox(height: 28),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: scheme.onSurface,
            ),
            children: [
              TextSpan(text: '${model.titleLead} '),
              TextSpan(
                text: model.titleAccent,
                style: TextStyle(color: scheme.secondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          model.tagline,
          style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({required this.viewModel});

  final SplashViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: viewModel.progress),
          duration: viewModel.loadDuration,
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => Container(
            width: 210,
            height: 4,
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: viewModel.isReady ? scheme.secondary : scheme.outline,
              ),
            ),
            const SizedBox(width: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                viewModel.statusLabel,
                key: ValueKey(viewModel.statusLabel),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2.6,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterBadge extends StatelessWidget {
  const _FooterBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_rounded, size: 18, color: scheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
