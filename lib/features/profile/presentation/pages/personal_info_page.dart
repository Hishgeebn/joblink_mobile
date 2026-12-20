import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_svg.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/motion/motion.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/snackbars.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/profile_repository.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/settings_widgets.dart';
import 'profile_page.dart';
import '../../../../core/l10n/tr.dart';

/// Choices for "Хүйс (заавал биш)"; '' means not given.
Map<String, String> get genderLabels => trMap(_genderLabels);

const _genderLabels = {
  'male': 'Эрэгтэй',
  'female': 'Эмэгтэй',
  'other': 'Бусад',
};

/// "Хувийн мэдээлэл": photo, surname, name, location and (optional) gender.
class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _repo = getIt<ProfileRepository>();
  final _formKey = GlobalKey<FormState>();
  late final AuthUser? _user = context.read<AuthCubit>().state.user;
  late final _last = TextEditingController(text: _user?.lastName);
  late final _first = TextEditingController(text: _user?.firstName);
  final _location = TextEditingController();
  bool _uploading = false;

  /// The location as saved, once loaded; null until then.
  String? _savedLocation;

  /// Gender as chosen and as saved ('' = not given). Employers never see it.
  String _gender = '';
  String _savedGender = '';

  @override
  void initState() {
    super.initState();
    for (final c in [_last, _first, _location]) {
      c.addListener(_onEdit);
    }
    _repo.personal().then((v) {
      if (!mounted) return;
      // Don't wipe what the user already typed or picked while it loaded.
      if (_location.text.isEmpty) _location.text = v.location;
      setState(() {
        if (_gender == _savedGender) _gender = v.gender;
        _savedLocation = v.location;
        _savedGender = v.gender;
      });
    }, onError: (_) {});
  }

  void _onEdit() => setState(() {});

  /// Whether anything differs from what's saved; Save waits for it.
  bool get _changed =>
      _last.text.trim() != (_user?.lastName ?? '') ||
      _first.text.trim() != (_user?.firstName ?? '') ||
      _location.text.trim() != (_savedLocation ?? '') ||
      _gender != _savedGender;

  @override
  void dispose() {
    _last.dispose();
    _first.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (image == null) return;
    setState(() => _uploading = true);
    try {
      final user = await _repo.uploadPhoto(image.path);
      if (mounted) context.read<AuthCubit>().updated(user);
    } catch (_) {
      if (mounted) {
        context.showMessage(tr('Зураг оруулж чадсангүй. Дахин оролдоно уу.'));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.select((AuthCubit c) => c.state.user?.photo);
    return BlocProvider(
      create: (_) => ProfileActionCubit<AuthUser>(),
      child: BlocConsumer<ProfileActionCubit<AuthUser>, SubmitState<AuthUser>>(
        listener: (context, state) {
          if (state.status == SubmitStatus.failure) {
            context.showMessage(state.error!);
          }
          if (state.status == SubmitStatus.success) {
            context.read<AuthCubit>().updated(state.data!);
            context.showMessage(tr('Мэдээлэл хадгалагдлаа.'));
            context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              AppBackBar(title: tr('Хувийн мэдээлэл')),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: staggered([
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(
                            tr('Таны тухай мэдээлэл'),
                            style: AppTextStyles.h6,
                          ),
                          Text(
                            tr('CV-д тань орох хувийн мэдээллээ бөглөнө үү.'),
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lgWide,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.lgWide,
                          children: [
                            Row(
                              spacing: AppSpacing.sm,
                              children: [
                                FadeSwitcher(
                                  alignment: Alignment.center,
                                  child: ProfileAvatar(
                                    key: ValueKey(photo),
                                    photo: photo,
                                    radius: AppRadius.xxl,
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: AppSpacing.sm,
                                    children: [
                                      Text(
                                        tr('Таны тухай мэдээлэл'),
                                        style: AppTextStyles.caption1Bold,
                                      ),
                                      Text(
                                        tr(
                                          'CV-д тань орох хувийн мэдээллээ бөглөнө үү.',
                                        ),
                                        style: AppTextStyles.caption2.copyWith(
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Pressable(
                                  child: FilledButton(
                                    onPressed: _uploading ? null : _pickPhoto,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.btnPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.xs,
                                      ),
                                      minimumSize: const Size(0, 24),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.sm,
                                        ),
                                      ),
                                    ),
                                    child: _uploading
                                        ? const SizedBox.square(
                                            dimension: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            tr('Зураг нэмэх'),
                                            style: AppTextStyles.caption1
                                                .copyWith(color: Colors.white),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.borderPrimary,
                            ),
                            AppTextField(
                              label: tr('Овог'),
                              hint: tr('Овгоо оруулна уу'),
                              controller: _last,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                            ),
                            AppTextField(
                              label: tr('Нэр'),
                              hint: tr('Нэрээ оруулна уу'),
                              controller: _first,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                              validator: Validators.required(
                                tr('Нэрээ оруулна уу.'),
                              ),
                            ),
                            AppTextField(
                              label: tr('Байршил'),
                              hint: tr('Гэрийн хаяг оруулна уу'),
                              controller: _location,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                            ),
                            _GenderField(
                              value: _gender,
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: tr('Мэдээлэл Хадгалах'),
                        loading: state.isLoading,
                        onPressed: !_changed
                            ? null
                            : () {
                                if (!_formKey.currentState!.validate()) return;
                                FocusScope.of(context).unfocus();
                                context
                                    .read<ProfileActionCubit<AuthUser>>()
                                    .submit(
                                      () => _repo.savePersonal(
                                        firstName: _first.text.trim(),
                                        lastName: _last.text.trim(),
                                        location: _location.text.trim(),
                                        gender: _gender,
                                      ),
                                    );
                              },
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Хүйс" with "Заавал биш" under it: a grey select like the text fields.
class _GenderField extends StatelessWidget {
  const _GenderField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.body2.copyWith(color: AppColors.textPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(tr('Хүйс'), style: AppTextStyles.caption1Bold),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            DropdownButtonFormField<String>(
              // null shows "Сонгох"; picking "Хариулахгүй" clears it again.
              initialValue: value.isEmpty ? null : value,
              key: ValueKey(value),
              isExpanded: true,
              hint: Text(
                tr('Сонгох'),
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              icon: appSvg(AppAssets.chevronDown, width: 18, height: 18),
              style: text,
              dropdownColor: AppColors.bgPrimary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                for (final MapEntry(:key, value: label) in genderLabels.entries)
                  DropdownMenuItem(value: key, child: Text(label)),
                DropdownMenuItem(
                  value: '',
                  child: Text(
                    tr('Хариулахгүй'),
                    style: text.copyWith(color: AppColors.textTertiary),
                  ),
                ),
              ],
              onChanged: (v) => onChanged(v ?? ''),
            ),
            Text(
              tr('Заавал биш'),
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
