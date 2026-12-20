import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/cv_chat.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../core/l10n/tr.dart';

/// One chat message: the assistant on the left with its sparkle avatar, the
/// user on the right with a grey avatar.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, this.userName = ''});

  final ChatMessage message;
  final String userName;

  bool get _mine => message.author == ChatAuthor.user;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _mine ? AppColors.fgSecondary : AppColors.bgBrandSecondary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: _mine ? null : appSvg(AppAssets.sparkle, width: 24, height: 24),
    );
    final body = Flexible(
      child: Column(
        crossAxisAlignment: _mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(
            _mine ? userName : tr('AI туслах'),
            style: _mine
                ? AppTextStyles.caption2Medium
                : AppTextStyles.caption2Bold,
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.bgBrandBubble,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              message.text,
              style:
                  (_mine
                          ? AppTextStyles.caption2
                          : AppTextStyles.caption2Medium)
                      .copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
    // Slides in from its own side; the assistant's reply waits a beat after
    // the user's message so the exchange reads as a conversation.
    return FadeSlideIn(
      delay: _mine ? Duration.zero : const Duration(milliseconds: 120),
      offset: Offset(_mine ? 24 : -24, 6),
      scale: 0.96,
      child: Padding(
        padding: EdgeInsets.only(left: _mine ? 60 : 0, right: _mine ? 0 : 20),
        child: Row(
          mainAxisAlignment: _mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: _mine ? [body, avatar] : [avatar, body],
        ),
      ),
    );
  }
}
