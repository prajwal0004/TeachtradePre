import 'package:flutter/material.dart';

import '../models/onboarding_model.dart';

/// Holds the onboarding slides and the current page state.
/// Navigation out of onboarding is handled by the page via its callback.
class OnboardingViewModel extends ChangeNotifier {
  final PageController pageController = PageController();

  final List<OnboardingModel> pages = const [
    OnboardingModel(
      title: 'Trade skills,\nnot cash.',
      description: 'Teach what you know for an hour, and learn something new in return—zero subscriptions or fees.',
      illustration: OnboardingIllustration.tradeCards,
    ),
    OnboardingModel(
      title: 'Every hour\nis tracked.',
      description: 'Our verified peer ledger keeps every exchange fair, transparent, and protected.',
      illustration: OnboardingIllustration.ledger,
    ),
    OnboardingModel(
      title: 'Learn at your\nown pace.',
      description: 'Redeem your earned teaching credits for 1-on-1 mentorship or self-paced courses.',
      illustration: OnboardingIllustration.learning,
      buttonLabel: 'Get Started',
      showHeader: false,
    ),
  ];

  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  OnboardingModel get currentPage => pages[_currentIndex];

  bool get isFirstPage => _currentIndex == 0;

  bool get isLastPage => _currentIndex == pages.length - 1;

  /// Called by the PageView when the visible page changes (swipe or button).
  void onPageChanged(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }

  Future<void> nextPage() async {
    if (isLastPage) return;
    await pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> previousPage() async {
    if (isFirstPage) return;
    await pageController.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
