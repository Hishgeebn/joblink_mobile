import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

// Generated from the SVG colours: icons drawn only in brand purples, and icons
// drawn only in near-black (or with no colour, which is black).
const _brandIcons = {
  'answer_no.svg',
  'arrow_right_brand.svg',
  'bell_outline.svg',
  'bookmark_button.svg',
  'calendar.svg',
  'chat_bubbles.svg',
  'check_brand.svg',
  'check_brand_lg.svg',
  'check_brand_sm.svg',
  'chevron_right_brand.svg',
  'clock.svg',
  'clock_sm.svg',
  'cv_document.svg',
  'document_add.svg',
  'download_arrow.svg',
  'download_box.svg',
  'file_text.svg',
  'folder.svg',
  'eye_cross.svg',
  'filter.svg',
  'home_bell.svg',
  'info_hexagon.svg',
  'job_engineer.svg',
  'job_finance.svg',
  'job_it.svg',
  'job_management.svg',
  'job_other.svg',
  'job_sales.svg',
  'language.svg',
  'lightbulb.svg',
  'lock.svg',
  'mail.svg',
  'message_chat.svg',
  'message_chat_brand.svg',
  'moon.svg',
  'moon_add.svg',
  'more_actions.svg',
  'nav_home.svg',
  'notif_suitcase.svg',
  'office.svg',
  'pen_edit.svg',
  'phone.svg',
  'pin.svg',
  'plus_small.svg',
  'profile.svg',
  'radio_checked.svg',
  'reset_circle.svg',
  'settings_round.svg',
  'sheet_handle.svg',
  'shield_file.svg',
  'shield_plus.svg',
  'sparkle.svg',
  'sparkle_brand_sm.svg',
  'sparkle_sm.svg',
  'stars_small.svg',
  'suitcase.svg',
  'suitcase_check.svg',
  'user_brand.svg',
  'user_edit.svg',
  'user_row.svg',
  'work_job.svg',
};
const _darkIcons = {
  'arrow_left.svg',
  'arrow_right.svg',
  'bookmark_filled.svg',
  'chat_message.svg',
  'cv_file.svg',
  'download_white.svg',
  'eye_cross_dark.svg',
  'nav_jobs.svg',
  'nav_notifications.svg',
  'nav_profile.svg',
  'nav_saved.svg',
  'phone_line.svg',
  'pin_sm.svg',
  'plus.svg',
  'search_sm.svg',
  'suitcase_check_sm.svg',
};

/// An SVG icon that follows the theme: near-black icons turn light in dark
/// mode, and brand-purple icons take the accent colour.
Widget appSvg(
  String asset, {
  double? width,
  double? height,
  ColorFilter? colorFilter,
}) {
  final name = asset.split('/').last;
  ColorFilter? tint;
  if (AppColors.isDark && _darkIcons.contains(name)) {
    tint = ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn);
  } else if (AppColors.accent != AppAccent.purple &&
      _brandIcons.contains(name)) {
    tint = ColorFilter.mode(AppColors.strokePrimary, BlendMode.srcIn);
  }
  return SvgPicture.asset(
    asset,
    width: width,
    height: height,
    colorFilter: colorFilter ?? tint,
  );
}
