import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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

/// "Хувийн мэдээлэл": photo, surname, name and location.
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

  @override
  void initState() {
    super.initState();
    for (final c in [_last, _first, _location]) {
      c.addListener(_onEdit);
    }
    _repo.location().then((v) {
      if (!mounted) return;
      // Don't wipe what the user already typed while it loaded.
      if (_location.text.isEmpty) _location.text = v;
      setState(() => _savedLocation = v);
    }, onError: (_) {});
  }

  void _onEdit() => setState(() {});

  /// Whether anything differs from what's saved; Save waits for it.
  bool get _changed =>
      _last.text.trim() != (_user?.lastName ?? '') ||
      _first.text.trim() != (_user?.firstName ?? '') ||
      _location.text.trim() != (_savedLocation ?? '');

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
        context.showMessage('Зураг оруулж чадсангүй. Дахин оролдоно уу.');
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
            context.showMessage('Мэдээлэл хадгалагдлаа.');
            context.pop();
          }
        },
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              const AppBackBar(title: 'Хувийн мэдээлэл'),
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
                          Text('Таны тухай мэдээлэл', style: AppTextStyles.h6),
                          Text(
                            'CV-д тань орох хувийн мэдээллээ бөглөнө үү.',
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
                                        'Таны тухай мэдээлэл',
                                        style: AppTextStyles.caption1Bold,
                                      ),
                                      Text(
                                        'CV-д тань орох хувийн мэдээллээ бөглөнө үү.',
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
                                            'Зураг нэмэх',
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
                              label: 'Овог',
                              hint: 'Овгоо оруулна уу',
                              controller: _last,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                            ),
                            AppTextField(
                              label: 'Нэр',
                              hint: 'Нэрээ оруулна уу',
                              controller: _first,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                              validator: Validators.required(
                                'Нэрээ оруулна уу.',
                              ),
                            ),
                            AppTextField(
                              label: 'Байршил',
                              hint: 'Гэрийн хаяг оруулна уу',
                              controller: _location,
                              variant: AppTextFieldVariant.outlined,
                              fillColor: AppColors.bgSecondary,
                              bordered: false,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Мэдээлэл Хадгалах',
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
