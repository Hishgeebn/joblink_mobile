import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_svg.dart';

/// The bookmark: outlined when not saved, filled brand when saved.
class SaveIcon extends StatelessWidget {
  const SaveIcon({super.key, required this.saved, required this.onTap});

  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: saved ? 'Хадгалсанаас хасах' : 'Хадгалах',
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: saved
            ? Icon(Icons.bookmark, size: 24, color: AppColors.btnPrimary)
            : appSvg(AppAssets.navSaved, width: 24, height: 24),
      ),
    );
  }
}
