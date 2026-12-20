import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/cv_data.dart';
import '../../../../core/l10n/tr.dart';

/// The CV as a document card ("CV(AI)" in Figma), from the profile.
class CvPreviewCard extends StatelessWidget {
  const CvPreviewCard({super.key, required this.data});

  final CvData data;

  static final _month = DateFormat('yyyy.MM');

  @override
  Widget build(BuildContext context) {
    final body = AppTextStyles.caption2;
    final text = body.copyWith(color: AppColors.textPrimary);
    final contact = [
      data.location,
      data.email,
      data.phone,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 4),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.btnPrimary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  data.initials,
                  style: AppTextStyles.body1Bold.copyWith(color: Colors.black),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.fullName.toUpperCase(), style: AppTextStyles.h6),
                    if (data.headline.isNotEmpty)
                      Text(data.headline, style: AppTextStyles.caption2Medium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (contact.isNotEmpty)
            Text(contact, style: AppTextStyles.caption2Medium),
          if (data.bio.isNotEmpty) ...[
            Text(tr('Танилцуулга'), style: AppTextStyles.caption1Bold),
            Text(data.bio, style: text),
          ],
          if (data.experience.isNotEmpty) ...[
            Text(tr('АЖЛЫН ТУРШЛАГА'), style: AppTextStyles.caption1Bold),
            for (final e in data.experience)
              Text(
                '${e.title}\n${e.company} · ${_month.format(e.start)} – '
                '${e.isCurrent || e.end == null ? tr('одоо') : _month.format(e.end!)}'
                '${e.description.isEmpty ? '' : '\n${e.description}'}',
                style: text,
              ),
          ],
          if (data.education.isNotEmpty) ...[
            Text(tr('БОЛОВСРОЛ'), style: AppTextStyles.caption1Bold),
            for (final e in data.education)
              Text(
                [
                  e.school,
                  e.fieldOfStudy,
                  e.endYear?.toString() ?? '',
                ].where((s) => s.isNotEmpty).join(' · '),
                style: text,
              ),
          ],
          if (data.skills.isNotEmpty) ...[
            Text(tr('УР ЧАДВАР'), style: AppTextStyles.caption1Bold),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final skill in data.skills)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgBrandSecondary,
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                    ),
                    child: Text(
                      skill,
                      style: AppTextStyles.caption2Bold.copyWith(
                        color: AppColors.textBrandHover,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
