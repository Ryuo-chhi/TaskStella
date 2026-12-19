import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:task_stella/ui/screens/onboarding/onboarding_card.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// 3-page onboarding flow with stationary Skip, SmoothPageIndicator,
/// and Next / Get Started controls.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Onboarding slide data shown inside the PageView.
  static const List<OnboardingCard> _slides = [
    OnboardingCard(
      title: 'Plan your studies',
      subtitle: 'Add tasks and assignments, and see your day at a glance.',
      image: 'assets/mascots/image_onboarding-1.png',
    ),
    OnboardingCard(
      title: 'Focus without distractions',
      subtitle: 'Run study timer sessions with calming ambient sounds.',
      image: 'assets/mascots/image_onboarding-2.png',
    ),
    OnboardingCard(
      title: 'Earn coins & customize',
      subtitle:
          'Finish focus sessions to unlock cozy themes, sounds, and companions.',
      image: 'assets/mascots/image_onboarding-3.png',
    ),
  ];

  // Controller and current page tracking.
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _slides.length - 1;

  // Release PageController resources when the screen is removed.
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Advance to the next slide, or finish onboarding on the last slide.
  void _handleNext() {
    if (_isLastPage) {
      widget.onComplete();
    } else {
      _pageController.nextPage(
        duration: AppTokens.durationMotion,
        curve: AppTokens.curveMotion,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read theme colors and text styles once per build.
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: stationary Skip button (hidden on the last slide without shifting layout).
            Padding(
              padding: const EdgeInsets.only(
                left: AppTokens.screenPadding,
                right: AppTokens.screenPadding,
                top: AppTokens.space16,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Visibility(
                  visible: !_isLastPage,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: widget.onComplete,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.textSecondary,
                      textStyle: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: const Text('Skip'),
                  ),
                ),
              ),
            ),
            // Swipeable onboarding cards (illustration, title, and subtitle).
            Expanded(
              flex: 5,
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: _slides,
              ),
            ),
            const SizedBox(height: AppTokens.space24),
            // Page indicator dots (stays fixed while slides swipe).
            SmoothPageIndicator(
              controller: _pageController,
              count: _slides.length,
              effect: ExpandingDotsEffect(
                activeDotColor: colors.primary,
                dotColor: colors.divider,
                dotHeight: AppTokens.space8,
                dotWidth: AppTokens.space8,
                expansionFactor: 3,
                spacing: AppTokens.space8,
              ),
              onDotClicked: (index) {
                _pageController.animateToPage(
                  index,
                  duration: AppTokens.durationMotion,
                  curve: AppTokens.curveMotion,
                );
              },
            ),
            // Flexible space separating the indicator from the bottom button.
            const Spacer(flex: 2),
            // Bottom primary CTA: advances pages or completes onboarding on the last slide.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.screenPadding,
                0,
                AppTokens.screenPadding,
                AppTokens.space24,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    textStyle: textTheme.labelLarge,
                  ),
                  onPressed: _handleNext,
                  child: Text(_isLastPage ? 'Get Started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
