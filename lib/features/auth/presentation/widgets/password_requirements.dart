import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';

/// "Нууц үгийн шаардлага" box; each rule ticks once [password] meets it.
class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgBrandPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text('Нууц үгийн шаардлага', style: AppTextStyles.body2Bold),
          ),
          _Rule('8-аас дээш тэмдэгт', met: PasswordRules.longEnough(password)),
          _Rule('Том болон жижиг үсэг', met: PasswordRules.mixedCase(password)),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.label, {required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.lg,
      children: [
        met
            ? Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 14, color: Colors.white),
              )
            : SvgPicture.asset(AppAssets.radioUnchecked, width: 20, height: 20),
        Text(label, style: AppTextStyles.caption1),
      ],
    );
  }
}
