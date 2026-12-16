import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/app_top_bar.dart';

/// Placeholder until the home screen is built.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          AppTopBar(),
          Expanded(child: Center(child: Text('Home'))),
        ],
      ),
    );
  }
}
