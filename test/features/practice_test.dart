import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/core/network/api_exception.dart';
import 'package:joblink/features/home/presentation/widgets/home_widgets.dart';
import 'package:joblink/features/interviews/data/practice_repository.dart';
import 'package:joblink/features/interviews/domain/practice.dart';

import '../helpers.dart';

class MockPracticeRepository extends Mock implements PracticeRepository {}

Map<String, dynamic> _turn(int n, {String? answer, String? feedback}) => {
  'id': n,
  'number': n,
  'question': 'Асуулт $n?',
  'answer': answer ?? '',
  'feedback': feedback ?? '',
  'feedback_source': feedback == null ? '' : 'ai',
  'answered_at': answer == null ? null : '2026-12-20T10:00:00Z',
};

PracticeSession _session({
  required List<Map<String, dynamic>> turns,
  bool finished = false,
  int? score,
  String source = '',
}) => PracticeSession.fromJson({
  'id': 9,
  'kind': 'hr',
  'question_count': 2,
  'answered_count': turns.where((t) => t['answered_at'] != null).length,
  'status': finished ? 'finished' : 'active',
  'started_at': '2026-12-20T10:00:00Z',
  'score': score,
  'feedback_source': source,
  'summary': finished ? 'Ерөнхийдөө сайн ярилцлага.' : '',
  'strengths': finished ? ['Тодорхой жишээ өгсөн'] : [],
  'improvements': finished ? ['Үр дүнгээ тоогоор хэл'] : [],
  'turns': turns,
  'current': finished
      ? null
      : turns.where((t) => t['answered_at'] == null).firstOrNull,
});

Future<MockPracticeRepository> _setUp(WidgetTester tester) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  final repo = MockPracticeRepository();
  getIt
    ..unregister<PracticeRepository>()
    ..registerSingleton<PracticeRepository>(repo);
  when(repo.mine).thenAnswer((_) async => []);
  return repo;
}

void _push(WidgetTester tester, String route) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);

void main() {
  test('a session reads from the API', () {
    final s = _session(
      turns: [_turn(1, answer: 'Тийм', feedback: 'Сайн.')],
    );
    expect(s.kind, PracticeKind.hr);
    expect(s.answeredCount, 1);
    expect(s.turns.single.aiFeedback, isTrue);
    expect(s.current, isNull);
    expect(PracticeKind.parse('full'), PracticeKind.full);
  });

  testWidgets('start, answer each question, then the result', (tester) async {
    final repo = await _setUp(tester);
    when(() => repo.start(PracticeKind.hr))
        .thenAnswer((_) async => _session(turns: [_turn(1)]));
    when(() => repo.answer(9, 'Би багаар ажиллах дуртай.')).thenAnswer(
      (_) async => _session(
        turns: [
          _turn(1, answer: 'Би багаар ажиллах дуртай.', feedback: 'Жишээ нэм.'),
          _turn(2),
        ],
      ),
    );
    final done = _session(
      finished: true,
      score: 82,
      source: 'ai',
      turns: [
        _turn(1, answer: 'Би багаар ажиллах дуртай.', feedback: 'Жишээ нэм.'),
        _turn(2, answer: 'Тийм.', feedback: 'Дэлгэрүүл.'),
      ],
    );
    when(() => repo.answer(9, 'Тийм.')).thenAnswer((_) async => done);
    when(() => repo.get(9)).thenAnswer((_) async => done);

    await pumpApp(tester);
    _push(tester, Routes.interviewPrep);
    await tester.pumpAndSettle();

    // A kind must be picked first.
    await tester.tap(find.text('Ярилцлага Эхлүүлэх'));
    await tester.pump();
    expect(find.text('Ярилцлагын төрлөө сонгоно уу.'), findsOneWidget);
    await tester.tap(find.text('HR ярилцлага'));
    await tester.tap(find.text('Ярилцлага Эхлүүлэх'));
    await tester.pumpAndSettle();

    expect(find.text('Асуулт 1?'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Би багаар ажиллах дуртай.');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Жишээ нэм.'), findsOneWidget);
    expect(find.text('AI санал'), findsOneWidget);
    expect(find.text('Асуулт 2?'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Тийм.');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1)); // the pause before results
    await tester.pumpAndSettle();

    expect(find.text('Ярилцлагын дүгнэлт'), findsOneWidget);
    expect(find.text('82'), findsOneWidget);
    expect(find.text('Ерөнхийдөө сайн ярилцлага.'), findsOneWidget);
    expect(find.text('Тодорхой жишээ өгсөн'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Дахин дадлага хийх'), 200);
    expect(find.text('Дахин дадлага хийх'), findsOneWidget);
  });

  testWidgets('finishing early asks first; no AI means no score', (
    tester,
  ) async {
    final repo = await _setUp(tester);
    final open = _session(
      turns: [
        _turn(1, answer: 'Тийм', feedback: 'AI үнэлгээ одоогоор боломжгүй.'),
        _turn(2),
      ],
    );
    when(() => repo.get(9)).thenAnswer((_) async => open);
    final ended = _session(finished: true, source: 'fallback', turns: []);
    when(() => repo.finish(9)).thenAnswer((_) async => ended);

    await pumpApp(tester);
    _push(tester, Routes.practiceResume(9));
    await tester.pumpAndSettle();
    expect(find.text('Асуулт 2?'), findsOneWidget);

    await tester.tap(find.text('Дуусгах'));
    await tester.pumpAndSettle();
    expect(find.text('Дадлагыг дуусгах уу?'), findsOneWidget);
    when(() => repo.get(9)).thenAnswer((_) async => ended);
    await tester.tap(find.text('Дуусгах').last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    verify(() => repo.finish(9)).called(1);
    expect(find.text('Оноо гараагүй'), findsOneWidget);
    expect(find.text('Ерөнхий зөвлөмж'), findsOneWidget);
  });

  testWidgets('a start that fails can be retried', (tester) async {
    final repo = await _setUp(tester);
    when(() => repo.start(PracticeKind.full)).thenThrow(
      const ApiException('Өдөрт 10 хүртэл дадлага эхлүүлэх боломжтой.'),
    );
    await pumpApp(tester);
    _push(tester, Routes.practiceStart(PracticeKind.full));
    await tester.pumpAndSettle();
    expect(
      find.text('Өдөрт 10 хүртэл дадлага эхлүүлэх боломжтой.'),
      findsOneWidget,
    );
    when(() => repo.start(PracticeKind.full))
        .thenAnswer((_) async => _session(turns: [_turn(1)]));
    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();
    expect(find.text('Асуулт 1?'), findsOneWidget);
  });

  testWidgets('home counts the finished practices', (tester) async {
    await _setUp(tester);
    await pumpApp(tester);
    final tile = find.ancestor(
      of: find.text('Ярилцлагын бэлтгэл'),
      matching: find.byType(StatTile),
    );
    await tester.scrollUntilVisible(tile, 100);
    await tester.pumpAndSettle();
    expect(find.descendant(of: tile, matching: find.text('4')), findsOneWidget);
  });
}
