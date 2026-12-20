import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../core/l10n/tr.dart';

/// The bookmark: outlined when not saved, filled brand when saved. Pops when
/// it changes, so the tap reads as done.
class SaveIcon extends StatelessWidget {
  const SaveIcon({super.key, required this.saved, required this.onTap});

  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: saved ? tr('Хадгалсанаас хасах') : tr('Хадгалах'),
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: PopOnChange(
          trigger: saved,
          child: saved
              ? appSvg(AppAssets.bookmarkFilled, width: 24, height: 24)
              : appSvg(AppAssets.navSaved, width: 24, height: 24),
        ),
      ),
    );
  }
}
