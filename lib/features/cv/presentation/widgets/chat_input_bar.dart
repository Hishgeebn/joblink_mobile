import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/l10n/tr.dart';

/// Rounded bar with "+", a text field and the send button ("Input Bar").
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.onSend,
    this.onPlus,
    this.enabled = true,
    this.hint,
    this.maxLines = 3,
  });

  final ValueChanged<String> onSend;

  /// The "+" that uploads a CV file; none without it.
  final VoidCallback? onPlus;

  /// Off while the current question is answered with a card.
  final bool enabled;
  final String? hint;

  /// Lines the field grows to before it scrolls.
  final int maxLines;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          if (widget.onPlus case final onPlus?)
            IconButton(
              onPressed: onPlus,
              tooltip: tr('CV файл оруулах'),
              icon: appSvg(AppAssets.plus, width: 24, height: 24),
            )
          else
            const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              minLines: 1,
              maxLines: widget.maxLines,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText:
                    widget.hint ??
                    tr('Туршлага, боловсрол, хийсэн зүйлээ бичнэ үү...'),
                hintStyle: AppTextStyles.caption2.copyWith(
                  color: AppColors.fgSecondary,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
          Opacity(
            opacity: widget.enabled ? 1 : 0.5,
            child: Material(
              color: AppColors.btnPrimary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.enabled ? _send : null,
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: appSvg(AppAssets.sendArrow, width: 24, height: 24),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
