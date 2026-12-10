/// Which illustration a slide shows. The page maps each value to a widget.
enum OnboardingIllustration { tradeCards, ledger, learning }

/// Content for a single onboarding slide.
class OnboardingModel {
  const OnboardingModel({
    required this.title,
    required this.description,
    required this.illustration,
    this.buttonLabel = 'Next',
    this.showHeader = true,
  });

  /// Use '\n' for the manual line break.
  final String title;

  final String description;

  final OnboardingIllustration illustration;

  /// Label on the primary button for this slide.
  final String buttonLabel;

  /// Whether the logo + "Skip" header is visible on this slide.
  final bool showHeader;
}
