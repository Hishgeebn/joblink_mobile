import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/status_tag.dart';
import '../../domain/interview.dart';

/// "Шинэ урилга", "Зөвшөөрсөн", "Татгалзсан"... for an interview.
class InterviewTag extends StatelessWidget {
  const InterviewTag({super.key, required this.interview});

  final Interview interview;

  @override
  Widget build(BuildContext context) {
    final i = interview;
    final (label, icon, color, bg) = switch ((i.status, i.answer)) {
      ('cancelled', _) => (
        'Цуцлагдсан',
        AppAssets.chatWarningSm,
        AppColors.error,
        AppColors.bgErrorPrimary,
      ),
      ('completed', _) => (
        'Болсон',
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
      (_, InterviewAnswer.accepted) => (
        'Зөвшөөрсөн',
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
      (_, InterviewAnswer.reschedule) => (
        'Өөр цаг хүссэн',
        AppAssets.clockSm,
        AppColors.bgContainer,
        AppColors.bgBrandSecondary,
      ),
      (_, InterviewAnswer.declined) => (
        'Татгалзсан',
        AppAssets.chatWarningSm,
        AppColors.error,
        AppColors.bgErrorPrimary,
      ),
      _ when !i.canAnswer => (
        'Хугацаа дууссан',
        AppAssets.clockSm,
        AppColors.bgContainer,
        AppColors.bgBrandSecondary,
      ),
      _ => (
        'Шинэ урилга',
        AppAssets.checkSuccessSm,
        AppColors.success,
        AppColors.bgSuccessPrimary,
      ),
    };
    return StatusTag(label: label, icon: icon, color: color, background: bg);
  }
}
