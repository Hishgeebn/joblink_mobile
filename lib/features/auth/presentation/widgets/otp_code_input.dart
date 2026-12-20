import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../core/l10n/tr.dart';

/// Six boxes for a one-time code, backed by one hidden text field so paste
/// and SMS/email autofill work.
class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.onChanged,
    this.onCompleted,
    this.length = 6,
  });

  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  // Focus can move while the page is being torn down.
  void _focusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    setState(() {});
    widget.onChanged(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    return Stack(
      alignment: Alignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 9,
          children: [
            for (var i = 0; i < widget.length; i++)
              _Box(
                digit: i < code.length ? code[i] : null,
                active:
                    _focus.hasFocus &&
                    i == code.length.clamp(0, widget.length - 1),
              ),
          ],
        ),
        // Invisible field over the boxes takes the taps and the typing.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              showCursor: false,
              enableInteractiveSelection: false,
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
              onChanged: _changed,
            ),
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.active});

  final String? digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    // Each typed digit pops into its box; the focus ring glides along.
    return PopOnChange(
      trigger: digit,
      scale: 1.08,
      child: AnimatedContainer(
        duration: Motion.reduced(context) ? Duration.zero : Motion.fast,
        curve: Motion.enter,
        width: 44,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: active ? AppColors.actionPrimary : AppColors.bgPrimary,
          ),
        ),
        child: digit == null
            ? Text(
                '-',
                style: AppTextStyles.body2.copyWith(color: AppColors.textBrand),
              )
            : Text(digit!, style: AppTextStyles.h6),
      ),
    );
  }
}

/// "Код ирээгүй юу?" with a countdown before the code can be sent again.
class ResendCodeRow extends StatefulWidget {
  const ResendCodeRow({
    super.key,
    required this.onResend,
    this.wait = const Duration(seconds: 60),
  });

  /// The API sends nothing new within a minute, hence the default.
  final Duration wait;
  final VoidCallback onResend;

  @override
  State<ResendCodeRow> createState() => _ResendCodeRowState();
}

class _ResendCodeRowState extends State<ResendCodeRow> {
  late int _left;
  Stream<int>? _ticker;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _left = widget.wait.inSeconds;
    _ticker = Stream.periodic(
      const Duration(seconds: 1),
      (i) => widget.wait.inSeconds - i - 1,
    ).take(widget.wait.inSeconds);
  }

  String get _clock {
    final m = (_left ~/ 60).toString().padLeft(2, '0');
    final s = (_left % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              tr('Код ирээгүй юу?'),
              style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<int>(
            stream: _ticker,
            builder: (context, snapshot) {
              if (snapshot.hasData) _left = snapshot.data!;
              final waiting = _left > 0;
              return InkWell(
                onTap: waiting
                    ? null
                    : () {
                        widget.onResend();
                        setState(_start);
                      },
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    waiting
                        ? tr('Код илгээх ({0})', [_clock])
                        : tr('Код илгээх'),
                    style: AppTextStyles.body2.copyWith(
                      color: waiting
                          ? AppColors.textSecondary
                          : AppColors.textBrand,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
