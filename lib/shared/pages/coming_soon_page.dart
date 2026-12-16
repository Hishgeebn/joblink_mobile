import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../widgets/app_back_bar.dart';

/// A tab whose section isn't built yet.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBackBar(title: title, showBack: false),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    const Text('Тун удахгүй', style: AppTextStyles.h6),
                    Text(
                      'Энэ хэсэг удахгүй нэмэгдэнэ.',
                      style: AppTextStyles.body2,
                    ),
                    ?action,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
