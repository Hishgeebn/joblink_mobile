import 'package:flutter_test/flutter_test.dart';

import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/onboarding/data/onboarding_repository.dart';

import '../helpers.dart';

void main() {
  testWidgets('onboarding walks through all pages, then opens sign in', (
    tester,
  ) async {
    await setUpApp(onboarded: false);
    await pumpApp(tester);
    expect(
      find.text('Танд тохирох ажлыг хиймэл оюун ухаанаар'),
      findsOneWidget,
    );

    for (final title in [
      'Мэргэжлийн CV-г хялбархан бүтээ',
      'Ярилцлагадаа итгэлтэй бэлд',
    ]) {
      await tester.tap(find.text('Дараах'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }

    await tester.tap(find.text('Дараах'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Your Password?'), findsOneWidget);
    expect(getIt<OnboardingRepository>().isCompleted, isTrue);
  });
}
