import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../../../../shared/widgets/page_indicator.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/onboarding_item.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_slide.dart';
import '../../../../core/l10n/tr.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OnboardingCubit(getIt(), pageCount: onboardingItems.length),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _controller = PageController();
  bool _finishing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final cubit = context.read<OnboardingCubit>();
    if (_finishing) return;
    if (!cubit.isLastPage) {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      return;
    }
    // Taps while the preference saves would finish twice.
    _finishing = true;
    await cubit.complete();
    if (mounted) context.go(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay,
      child: Scaffold(
        body: Column(
          children: [
            const AppTopBar(),
            Expanded(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      Expanded(
                        child: FadeSlideIn(
                          scale: 0.96,
                          child: BlocBuilder<OnboardingCubit, int>(
                            // The current page flips at the swipe's halfway
                            // point, which is when its text rises in.
                            builder: (context, page) => PageView.builder(
                              controller: _controller,
                              itemCount: onboardingItems.length,
                              onPageChanged: context
                                  .read<OnboardingCubit>()
                                  .pageChanged,
                              itemBuilder: (_, i) => OnboardingSlide(
                                item: onboardingItems[i],
                                active: i == page,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FadeSlideIn.staggered(
                        index: 3,
                        child: BlocBuilder<OnboardingCubit, int>(
                          builder: (_, page) => PageIndicator(
                            count: onboardingItems.length,
                            current: page,
                          ),
                        ),
                      ),
                      // Space between the indicator and the button in the design.
                      const SizedBox(height: 60),
                      FadeSlideIn.staggered(
                        index: 4,
                        child: AppButton(
                          label: tr('Дараах'),
                          variant: AppButtonVariant.tonal,
                          radius: AppRadius.button,
                          onPressed: _next,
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
    );
  }
}
