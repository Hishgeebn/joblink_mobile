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
    // The profile can arrive after the card is shown.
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
          label: 'Утасны дугаар',
          hint: '9911 2233',
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          validator: Validators.required('Утасны дугаараа оруулна уу.'),
        ),
        ChatField(label: 'Имэйл хаяг', controller: _email, readOnly: true),
        ChatField(
          label: 'Байршил',
          hint: 'Улаанбаатар',
          controller: _location,
          validator: Validators.required('Байршлаа оруулна уу.'),
        ),
      ],
    );
  }
}

/// "Ажлын чиглэл": six cards; "Бусад" opens the full list.
class CareerAnswer extends StatelessWidget {
  const CareerAnswer({super.key, required this.onChosen});

  final ValueChanged<String> onChosen;

  static const _cards = [
    (AppAssets.jobManagement, 'Удирдлага'),
    (AppAssets.jobSales, 'Борлуулалт'),
    (AppAssets.jobFinance, 'Санхүү'),
    (AppAssets.jobIt, 'IT'),
    (AppAssets.jobEngineer, 'Инженер'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            const Text('Ажлын чиглэл', style: AppTextStyles.body1Bold),
            Text(
              'Өөрт тохирохыг сонгоно уу.',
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
                label: label,
                onTap: () => onChosen(label),
              ),
            ChoiceCard(
              icon: AppAssets.jobOther,
              label: 'Бусад',
              onTap: () async {
                final field = await showCareerSheet(context);
                if (field != null) onChosen(field);
              },
            ),
          ],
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
          label: 'Тийм',
          onTap: () => onAnswer(true),
        ),
        ChoiceCard(
          icon: AppAssets.answerNo,
          label: 'Үгүй',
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
        helpText: 'Ажиллаж эхэлсэн огноо',
      );
      if (start != null) setState(() => _start = start);
    } else {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1970),
        lastDate: now,
        helpText: 'Ажилласан хугацаа',
      );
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
          label: 'Байгууллага',
          hint: 'Байгууллагын нэр',
          controller: _company,
          validator: Validators.required('Байгууллагаа оруулна уу.'),
        ),
        ChatField(
          label: 'Албан тушаал',
          hint: 'Албан тушаал',
          controller: _title,
          validator: Validators.required('Албан тушаалаа оруулна уу.'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatField(
              label: 'Ажилласан хугацаа',
              hint: 'Сонгох',
              controller: _period,
              readOnly: true,
              onTap: _pickPeriod,
              validator: (_) => _start == null || (!_current && _end == null)
                  ? 'Ажилласан хугацаагаа сонгоно уу.'
                  : null,
            ),
            CheckboxListTile(
              value: _current,
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.btnPrimary,
              title: const Text(
                'Одоо ажиллаж байна',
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
  final _year = TextEditingController();

  @override
  void dispose() {
    _school.dispose();
    _field.dispose();
    _year.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChatFormCard(
      loading: widget.loading,
      onSubmit: () => widget.onSubmit(
        CvEducation(
          school: _school.text.trim(),
          fieldOfStudy: _field.text.trim(),
          endYear: int.tryParse(_year.text.trim()),
        ),
      ),
      fields: [
        ChatField(
          label: 'Сургуулийн нэр',
          hint: 'Сургуулийн нэр',
          controller: _school,
          validator: Validators.required('Сургуулиа оруулна уу.'),
        ),
        ChatField(label: 'Мэргэжил', hint: 'Мэргэжил', controller: _field),
        ChatField(
          label: 'Төгссөн он',
          hint: '2024',
          controller: _year,
          keyboardType: TextInputType.number,
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return null;
            final year = int.tryParse(text);
            return year == null || year < 1950 || year > DateTime.now().year + 6
                ? 'Он буруу байна.'
                : null;
          },
        ),
      ],
    );
  }
}
