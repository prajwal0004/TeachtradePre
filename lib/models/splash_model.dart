/// Static content and timing for the splash screen.
class SplashModel {
  const SplashModel({
    this.titleLead = 'Teach',
    this.titleAccent = 'Trade',
    this.tagline = 'Share Skills. Grow Together.',
    this.loadingLabel = 'LOADING',
    this.readyLabel = 'READY TO EXCHANGE',
    this.footerBadge = '100% Free Knowledge Barter Community',
    this.loadDuration = const Duration(milliseconds: 2200),
    this.readyHold = const Duration(milliseconds: 700),
  });

  /// "Teach" (dark) in the wordmark.
  final String titleLead;

  /// "Trade" (teal) in the wordmark.
  final String titleAccent;

  final String tagline;

  /// Shown while the progress bar is filling.
  final String loadingLabel;

  /// Shown once the bar is full.
  final String readyLabel;

  final String footerBadge;

  /// How long the progress bar takes to fill.
  final Duration loadDuration;

  /// How long the "ready" state stays visible before moving on.
  final Duration readyHold;
}
