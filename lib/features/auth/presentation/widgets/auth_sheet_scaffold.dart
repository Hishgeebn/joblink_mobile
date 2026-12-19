import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../shared/motion/motion.dart';

/// Sign in / sign up layout: the orb on a light brand background above a
/// white rounded sheet holding the form.
class AuthSheetScaffold extends StatelessWidget {
  const AuthSheetScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  static const _sheetRadius = Radius.circular(AppRadius.xxxl);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay,
      child: Scaffold(
        backgroundColor: AppColors.bgBrandPrimary,
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Expanded(
                      child: SafeArea(
                        bottom: false,
                        child: Center(
                          child: FadeSlideIn(
                            duration: Duration(milliseconds: 520),
                            offset: Offset.zero,
                            scale: 0.8,
                            child: _Orb(),
                          ),
                        ),
                      ),
                    ),
                    // A 1px top border that thins out along the corners: a grey
                    // rounded box behind the white one, shifted down by 1px.
                    FadeSlideIn(
                      offset: const Offset(0, 48),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.fgDisabled,
                          borderRadius: BorderRadius.vertical(
                            top: _sheetRadius,
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(top: 1),
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.sm + bottomInset,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgPrimary,
                            borderRadius: BorderRadius.vertical(
                              top: _sheetRadius,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.md,
                            children: [
                              Center(
                                child: appSvg(
                                  AppAssets.sheetHandle,
                                  width: 24,
                                  height: 8,
                                ),
                              ),
                              Center(
                                child: Text(title, style: AppTextStyles.h6),
                              ),
                              // The form's rows follow the sheet up one by one.
                              for (var i = 0; i < children.length; i++)
                                FadeSlideIn.staggered(
                                  index: i,
                                  base: Motion.stagger * 2,
                                  offset: const Offset(0, 12),
                                  child: children[i],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The design places the image rotated -90° and mirrored vertically.
class _Orb extends StatelessWidget {
  const _Orb();

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: 3,
      child: Transform.flip(
        flipY: true,
        child: Image.asset(
          AppAssets.authOrb,
          width: 188,
          height: 176,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
