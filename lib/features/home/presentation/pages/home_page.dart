import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';

import '../../../../shared/widgets/app_top_bar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

/// Placeholder until the home screen is built.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    return Scaffold(
      body: Column(
        children: [
          const AppTopBar(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user == null ? 'Home' : 'Сайн байна уу, ${user.firstName}',
                  ),
                  TextButton(
                    onPressed: () => context.push(Routes.cv),
                    child: const Text('CV үүсгэх'),
                  ),
                  TextButton(
                    onPressed: () => context.read<AuthCubit>().signOut(),
                    child: const Text('Гарах'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
