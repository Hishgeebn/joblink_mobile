import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/notifications/data/notification_repository.dart';
import 'package:joblink/features/notifications/domain/app_notification.dart';

import '../helpers.dart';

class MockNotifications extends Mock implements NotificationRepository {}

AppNotification _n(
  int id,
  String title, {
  String kind = 'announcement',
  bool isRead = false,
  DateTime? at,
}) => AppNotification(
  id: id,
  kind: kind,
  title: title,
  body: '',
  createdAt: at ?? DateTime.now(),
  isRead: isRead,
);

/// A signed-in seeker on the notifications tab.
Future<MockNotifications> _open(
  WidgetTester tester,
  List<AppNotification> items, {
  List<AppNotification>? next,
}) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  when(auth.me).thenAnswer(
    (_) async => const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
  );
  final repo = MockNotifications();
  getIt
    ..unregister<NotificationRepository>()
    ..registerSingleton<NotificationRepository>(repo);
  when(() => repo.list(page: any(named: 'page')))
      .thenAnswer((_) async => (items: items, hasMore: next != null));
  when(() => repo.list(page: 2))
      .thenAnswer((_) async => (items: next ?? const [], hasMore: false));
  await pumpApp(tester);
  getIt<AuthCubit>().signedIn(
    const AuthUser(id: 1, email: 'a@b.mn', role: 'seeker'),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .go(Routes.notifications);
  await tester.pumpAndSettle();
  return repo;
}

FontWeight? _weight(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.fontWeight;

void main() {
  testWidgets('groups by day and filters unread', (tester) async {
    await _open(tester, [
      _n(1, 'Шинэ ажлын санал', kind: 'interview_scheduled'),
      _n(2, 'Таны CV-г үзлээ', isRead: true),
      _n(
        3,
        'Бүртгэл амжилттай үүслээ',
        isRead: true,
        at: DateTime(2026, 11, 30),
      ),
    ]);
    expect(find.text('ӨНӨӨДӨР'), findsOneWidget);
    expect(find.text('ӨМНӨХ МЭДЭГДЭЛ'), findsOneWidget);
    expect(find.text('Бүртгэл амжилттай үүслээ'), findsOneWidget);

    await tester.tap(find.text('Уншаагүй'));
    await tester.pumpAndSettle();
    expect(find.text('Шинэ ажлын санал'), findsOneWidget);
    expect(find.text('Таны CV-г үзлээ'), findsNothing);
    expect(find.text('ӨМНӨХ МЭДЭГДЭЛ'), findsNothing);
  });

  testWidgets('opening one marks it read, and back if that fails', (
    tester,
  ) async {
    final repo = await _open(tester, [
      _n(1, 'Мэдэгдэл 1'),
      _n(2, 'Мэдэгдэл 2'),
    ]);
    when(() => repo.markRead(1)).thenAnswer((_) async {});
    when(() => repo.markRead(2)).thenThrow(Exception('offline'));
    expect(_weight(tester, 'Мэдэгдэл 1'), FontWeight.w700);

    await tester.tap(find.text('Мэдэгдэл 1'));
    await tester.pumpAndSettle();
    verify(() => repo.markRead(1)).called(1);
    expect(_weight(tester, 'Мэдэгдэл 1'), FontWeight.w400);

    await tester.tap(find.text('Мэдэгдэл 2'));
    await tester.pumpAndSettle();
    verify(() => repo.markRead(2)).called(1);
    expect(_weight(tester, 'Мэдэгдэл 2'), FontWeight.w700);
  });

  testWidgets('loads older pages', (tester) async {
    // The first page doesn't fill the screen, so the next comes at once.
    final repo = await _open(
      tester,
      [_n(1, 'Эхний')],
      next: [_n(2, 'Дараагийн')],
    );
    verify(() => repo.list(page: 2)).called(1);
    expect(find.text('Эхний'), findsOneWidget);
    expect(find.text('Дараагийн'), findsOneWidget);
  });

  testWidgets('the back arrow leads home', (tester) async {
    await _open(tester, [_n(1, 'Мэдэгдэл')]);
    await tester.tap(find.byTooltip('Буцах'));
    await tester.pumpAndSettle();
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      Routes.home,
    );
  });
}
