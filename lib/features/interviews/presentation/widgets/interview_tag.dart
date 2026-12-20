import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../domain/interview.dart';
import '../../../../core/l10n/tr.dart';

/// "Шинэ урилга", "Зөвшөөрсөн", "Татгалзсан"... for an interview.
class InterviewTag extends StatelessWidget {
  const InterviewTag({super.key, required this.interview});

  final Interview interview;

  @override
  Widget build(BuildContext context) {
    final i = interview;
    final (label, icon, color, bg) = switch ((i.status, i.answer)) {
      ('cancelled', _) => (
        tr('Цуцлагдсан'),
        AppAssets.chatWarningSm,
        AppColors.error,
        AppColors.bgErrorPrimary,
      ),
      ('completed', _) => (
        tr('Болсон'),
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
      (_, InterviewAnswer.accepted) => (
        tr('Зөвшөөрсөн'),
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
      (_, InterviewAnswer.reschedule) => (
        tr('Өөр цаг хүссэн'),
        AppAssets.clockSm,
        AppColors.bgContainer,
        AppColors.bgBrandSecondary,
      ),
      (_, InterviewAnswer.declined) => (
        tr('Татгалзсан'),
        AppAssets.chatWarningSm,
        AppColors.error,
        AppColors.bgErrorPrimary,
      ),
      _ when !i.canAnswer => (
        tr('Хугацаа дууссан'),
        AppAssets.clockSm,
        AppColors.bgContainer,
        AppColors.bgBrandSecondary,
      ),
      _ => (
        tr('Шинэ урилга'),
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
    };
    return StatusTag(label: label, icon: icon, color: color, background: bg);
  }
}
