import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joblink/app/app.dart';
import 'package:joblink/app/router.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/onboarding/data/onboarding_repository.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await getIt.reset();
    await configureDependencies();
  });

  testWidgets('onboarding walks through all pages, then opens home', (
    tester,
  ) async {
    await tester.pumpWidget(JobLinkApp(router: createRouter(getIt())));
    await tester.pumpAndSettle();
    expect(
      find.text('Танд тохирох ажлыг хиймэл оюун ухаанаар'),
      findsOneWidget,
    );

    await tester.tap(find.text('Дараах'));
    await tester.pumpAndSettle();
    expect(find.text('Мэргэжлийн CV-г хялбархан бүтээ'), findsOneWidget);

    await tester.tap(find.text('Дараах'));
    await tester.pumpAndSettle();
    expect(find.text('Ярилцлагадаа итгэлтэй бэлд'), findsOneWidget);

    await tester.tap(find.text('Дараах'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(getIt<OnboardingRepository>().isCompleted, isTrue);
  });
}
