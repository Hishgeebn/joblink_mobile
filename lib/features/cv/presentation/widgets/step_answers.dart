import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/cv_data.dart';
import 'career_sheet.dart';
import 'chat_form_card.dart';
import 'choice_card.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/radio_dot.dart';
import '../../../../core/l10n/tr.dart';

/// Phone, email (read-only: it is the login) and location.
class ContactAnswer extends StatefulWidget {
  const ContactAnswer({
    super.key,
    required this.data,
    required this.loading,
    required this.onSubmit,
  });

  final CvData data;
  final bool loading;
  final void Function(String phone, String location) onSubmit;

  @override
  State<ContactAnswer> createState() => _ContactAnswerState();
}

class _ContactAnswerState extends State<ContactAnswer> {
  late final _phone = TextEditingController(text: widget.data.phone);
  late final _email = TextEditingController(text: widget.data.email);
  late final _location = TextEditingController(text: widget.data.location);

  @override
  void didUpdateWidget(ContactAnswer old) {
    super.didUpdateWidget(old);
    // The profile can arrive after the card is shown. Only then, so a field
    // the user cleared isn't refilled on the next rebuild.
    if (old.data == widget.data) return;
    if (_phone.text.isEmpty) _phone.text = widget.data.phone;
    if (_email.text.isEmpty) _email.text = widget.data.email;
    if (_location.text.isEmpty) _location.text = widget.data.location;
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChatFormCard(
      loading: widget.loading,
      onSubmit: () =>
          widget.onSubmit(_phone.text.trim(), _location.text.trim()),
      fields: [
        ChatField(
          label: tr('Утасны дугаар'),
          hint: '9911 2233',
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          validator: Validators.required(tr('Утасны дугаараа оруулна уу.')),
        ),
        ChatField(label: tr('Имэйл хаяг'), controller: _email, readOnly: true),
        ChatField(
          label: tr('Байршил'),
          hint: tr('Улаанбаатар'),
          controller: _location,
          validator: Validators.required(tr('Байршлаа оруулна уу.')),
        ),
      ],
    );
  }
}

/// "Ажлын чиглэл": six cards ("Бусад" opens the full list), then
/// "Таны карьерын түвшин" and "Үргэлжлүүлэх".
class CareerAnswer extends StatefulWidget {
  const CareerAnswer({
    super.key,
    required this.loading,
    required this.onSubmit,
  });

  final bool loading;
  final void Function(String direction, String? level) onSubmit;

  @override
  State<CareerAnswer> createState() => _CareerAnswerState();
}

class _CareerAnswerState extends State<CareerAnswer> {
  static const _cards = [
    (AppAssets.jobManagement, 'Удирдлага'),
    (AppAssets.jobSales, 'Борлуулалт'),
    (AppAssets.jobFinance, 'Санхүү'),
    (AppAssets.jobIt, 'IT'),
    (AppAssets.jobEngineer, 'Инженер'),
  ];

  String? _direction;

  /// A field picked from the "Бусад" sheet; shown on that card.
  String? _other;
  String? _level;

  Future<void> _pickOther() async {
    final field = await showCareerSheet(context, selected: _other);
    if (field == null || !mounted) return;
    setState(() => _direction = _other = field);
  }

  @override
  Widget build(BuildContext context) {
    final direction = _direction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Text(tr('Ажлын чиглэл'), style: AppTextStyles.body1Bold),
            Text(
              tr('Өөрт тохирохыг сонгоно уу.'),
              style: AppTextStyles.caption2.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        ChoiceGrid(
          children: [
            for (final (icon, label) in _cards)
              ChoiceCard(
                icon: icon,
                label: tr(label),
                selected: direction == label,
                onTap: () => setState(() => _direction = label),
              ),
            ChoiceCard(
              icon: AppAssets.jobOther,
              label: _other ?? tr('Бусад'),
              selected: direction != null && direction == _other,
              onTap: _pickOther,
            ),
          ],
        ),
        FadeSlideIn(
          delay: Motion.staggerDelay(3),
          child: _LevelCard(
            selected: _level,
            onChanged: (level) => setState(() => _level = level),
          ),
        ),
        ChatContinueButton(
          large: true,
          loading: widget.loading,
          onPressed: direction == null
              ? null
              : () => widget.onSubmit(direction, _level),
        ),
      ],
    );
  }
}

/// "Таны карьерын түвшин": one of [careerLevels], as radio rows.
class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.selected, required this.onChanged});

  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 21,
        children: [
          Text(tr('Таны карьерын түвшин'), style: AppTextStyles.body2Bold),
          for (final (label, _) in careerLevels)
            Pressable(
              child: Material(
                color: AppColors.bgPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  side: BorderSide(
                    color: selected == label
                        ? AppColors.strokePrimary
                        : AppColors.borderPrimary,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(label),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      spacing: AppSpacing.md,
                      children: [
                        Expanded(
                          child: Text(
                            tr(label),
                            style: AppTextStyles.caption1Medium.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        PopOnChange(
                          trigger: selected == label,
                          child: RadioDot(selected: selected == label),
                        ),
                      ],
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

/// "Таны ур чадваруудаас сонгоно уу.": skill cards to pick several of, then
/// "Үргэлжлүүлэх". Others can still be typed in the input bar.
class SkillsAnswer extends StatefulWidget {
  const SkillsAnswer({
    super.key,
    required this.loading,
    required this.onSubmit,
  });

  final bool loading;
  final ValueChanged<List<String>> onSubmit;

  static const skills = [
    'Манлайлал',
    'Багаар ажиллах',
    'Харилцаа',
    'Excel',
    'PowerPoint',
    'Төлөвлөлт',
    'Асуудал шийдвэрлэх',
    'Цагийн менежмент',
  ];

  @override
  State<SkillsAnswer> createState() => _SkillsAnswerState();
}

class _SkillsAnswerState extends State<SkillsAnswer> {
  final _picked = <String>{};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ChoiceGrid(
          children: [
            for (final skill in SkillsAnswer.skills)
              ChoiceCard(
                label: tr(skill),
                selected: _picked.contains(skill),
                onTap: () => setState(
                  () => _picked.contains(skill)
                      ? _picked.remove(skill)
                      : _picked.add(skill),
                ),
              ),
          ],
        ),
        ChatContinueButton(
          large: true,
          loading: widget.loading,
          onPressed: _picked.isEmpty
              ? null
              : () => widget.onSubmit([
                  for (final s in SkillsAnswer.skills)
                    if (_picked.contains(s)) s,
                ]),
        ),
      ],
    );
  }
}

class YesNoAnswer extends StatelessWidget {
  const YesNoAnswer({super.key, required this.onAnswer});

  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    return ChoiceGrid(
      children: [
        ChoiceCard(
          icon: AppAssets.jobManagement,
          label: tr('Тийм'),
          onTap: () => onAnswer(true),
        ),
        ChoiceCard(
          icon: AppAssets.answerNo,
          label: tr('Үгүй'),
          onTap: () => onAnswer(false),
        ),
      ],
    );
  }
}

/// Company, title and the period worked (a date range, or a start date for a
/// current job).
class ExperienceAnswer extends StatefulWidget {
  const ExperienceAnswer({
    super.key,
    required this.loading,
    required this.onSubmit,
  });

  final bool loading;
  final ValueChanged<CvExperience> onSubmit;

  @override
  State<ExperienceAnswer> createState() => _ExperienceAnswerState();
}

class _ExperienceAnswerState extends State<ExperienceAnswer> {
  final _company = TextEditingController();
  final _title = TextEditingController();
  final _period = TextEditingController();
  DateTime? _start;
  DateTime? _end;
  bool _current = false;

  static final _format = DateFormat('yyyy.MM');

  @override
  void dispose() {
    _company.dispose();
    _title.dispose();
    _period.dispose();
    super.dispose();
  }

  void _showPeriod() => _period.text = _start == null
      ? ''
      : '${_format.format(_start!)} – ${_current
            ? 'одоо'
            : _end == null
            ? ''
            : _format.format(_end!)}';

  Future<void> _pickPeriod() async {
    final now = DateTime.now();
    if (_current) {
      final start = await showDatePicker(
        context: context,
        firstDate: DateTime(1970),
        lastDate: now,
        initialDate: _start ?? now,
        helpText: tr('Ажиллаж эхэлсэн огноо'),
      );
      if (!mounted) return;
      if (start != null) setState(() => _start = start);
    } else {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1970),
        lastDate: now,
        helpText: tr('Ажилласан хугацаа'),
      );
      if (!mounted) return;
      if (range != null) {
        setState(() {
          _start = range.start;
          _end = range.end;
        });
      }
    }
    _showPeriod();
  }

  @override
  Widget build(BuildContext context) {
    return ChatFormCard(
      loading: widget.loading,
      onSubmit: () => widget.onSubmit(
        CvExperience(
          title: _title.text.trim(),
          company: _company.text.trim(),
          start: _start!,
          end: _current ? null : _end,
          isCurrent: _current,
        ),
      ),
      fields: [
        ChatField(
          label: tr('Байгууллага'),
          hint: tr('Байгууллагын нэр'),
          controller: _company,
          validator: Validators.required(tr('Байгууллагаа оруулна уу.')),
        ),
        ChatField(
          label: tr('Албан тушаал'),
          hint: tr('Албан тушаал'),
          controller: _title,
          validator: Validators.required(tr('Албан тушаалаа оруулна уу.')),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatField(
              label: tr('Ажилласан хугацаа'),
              hint: tr('Сонгох'),
              controller: _period,
              readOnly: true,
              onTap: _pickPeriod,
              validator: (_) => _start == null || (!_current && _end == null)
                  ? tr('Ажилласан хугацаагаа сонгоно уу.')
                  : null,
            ),
            CheckboxListTile(
              value: _current,
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.btnPrimary,
              title: Text(
                tr('Одоо ажиллаж байна'),
                style: AppTextStyles.caption1,
              ),
              onChanged: (v) => setState(() {
                _current = v ?? false;
                _showPeriod();
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class EducationAnswer extends StatefulWidget {
  const EducationAnswer({
    super.key,
    required this.loading,
    required this.onSubmit,
  });

  final bool loading;
  final ValueChanged<CvEducation> onSubmit;

  @override
  State<EducationAnswer> createState() => _EducationAnswerState();
}

class _EducationAnswerState extends State<EducationAnswer> {
  final _school = TextEditingController();
  final _field = TextEditingController();
  final _levelText = TextEditingController();
  final _year = TextEditingController();
  String _level = '';

  @override
  void dispose() {
    _school.dispose();
    _field.dispose();
    _levelText.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _pickLevel() async {
    final level = await showEducationLevelSheet(context, selected: _level);
    if (level == null || !mounted) return;
    _level = level;
    _levelText.text = educationLevels[level]!;
  }

  @override
  Widget build(BuildContext context) {
    return ChatFormCard(
      loading: widget.loading,
      onSubmit: () => widget.onSubmit(
        CvEducation(
          school: _school.text.trim(),
          fieldOfStudy: _field.text.trim(),
          level: _level,
          endYear: int.tryParse(_year.text.trim()),
        ),
      ),
      fields: [
        ChatField(
          label: tr('Сургуулийн нэр'),
          hint: tr('Сургуулийн нэр'),
          controller: _school,
          validator: Validators.required(tr('Сургуулиа оруулна уу.')),
        ),
        ChatField(
          label: tr('Мэргэжил'),
          hint: tr('Мэргэжил'),
          controller: _field,
        ),
        ChatField(
          label: tr('Боловсролын зэрэг'),
          hint: tr('Сонгох'),
          controller: _levelText,
          readOnly: true,
          onTap: _pickLevel,
        ),
        ChatField(
          label: tr('Төгссөн он'),
          hint: '2024',
          controller: _year,
          keyboardType: TextInputType.number,
          // The API needs a year to date the entry by.
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return tr('Төгссөн оноо оруулна уу.');
            final year = int.tryParse(text);
            return year == null || year < 1950 || year > DateTime.now().year + 6
                ? tr('Он буруу байна.')
                : null;
          },
        ),
      ],
    );
  }
}
