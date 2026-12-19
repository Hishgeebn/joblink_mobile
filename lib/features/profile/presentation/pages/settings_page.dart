import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_back_bar.dart';
import '../widgets/settings_widgets.dart';

/// "Аппын тохиргоо".
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget group(String title, List<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        GroupTitle(title),
        SettingsCard(children: rows),
      ],
    );
    return Scaffold(
      body: Column(
        children: [
          const AppBackBar(title: 'Аппын тохиргоо'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: staggered([
                    group('ЕРӨНХИЙ ТОХИРГОО', [
                      SettingsRow(
                        icon: AppAssets.language,
                        label: 'Хэлний Тохиргоо',
                        onTap: () => context.push(Routes.language),
                      ),
                      SettingsRow(
                        icon: AppAssets.moon,
                        label: 'Гадаад Төрх',
                        onTap: () => context.push(Routes.appearance),
                      ),
                      SettingsRow(
                        icon: AppAssets.bellOutline,
                        label: 'Мэдэгдэл',
                        onTap: () => context.go(Routes.notifications),
                      ),
                    ]),
                    group('ХУВИЙН МЭДЭЭЛЭЛ', [
                      SettingsRow(
                        icon: AppAssets.userRow,
                        label: 'Хувийн мэдээлэл',
                        onTap: () => context.push(Routes.personalInfo),
                      ),
                      SettingsRow(
                        icon: AppAssets.phone,
                        label: 'Утасны дугаар',
                        onTap: () => context.push(Routes.phone),
                      ),
                      SettingsRow(
                        icon: AppAssets.mail,
                        label: 'И-мэйл хаяг',
                        onTap: () => context.push(Routes.email),
                      ),
                    ]),
                    group('НЭВТРЭХ БА АЮУЛГҮЙ БАЙДАЛ', [
                      SettingsRow(
                        icon: AppAssets.lock,
                        label: 'Нууц үг солих',
                        onTap: () => context.push(Routes.changePassword),
                      ),
                    ]),
                    group('БҮРТГЭЛИЙН УДИРДЛАГА', [
                      SettingsRow(
                        icon: AppAssets.downloadArrow,
                        label: 'Мэдээллээ татах',
                        onTap: () => context.push(Routes.exportData),
                      ),
                      SettingsRow(
                        icon: AppAssets.trash,
                        label: 'Бүртгэл устгах',
                        danger: true,
                        onTap: () => context.push(Routes.deleteAccount),
                      ),
                    ]),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
