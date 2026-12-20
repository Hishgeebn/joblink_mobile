import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/cv/data/cv_repository.dart';
import 'package:joblink/features/cv/domain/cv_analysis.dart';
import 'package:joblink/features/cv/domain/cv_data.dart';
import 'package:joblink/features/cv/presentation/cubit/cv_cubits.dart';

import '../../helpers.dart';

class MockCvRepository extends Mock implements CvRepository {}

const _data = CvData(
  firstName: 'Анужин',
  phone: '99112233',
  location: 'Улаанбаатар',
  skills: ['Excel'],
  resumeUrl: 'https://x.test/media/resumes/a.pdf',
);

final _aiJson = <String, dynamic>{
  'id': 1,
  'source': 'ai',
  'score': 86,
  'summary': 'Борлуулалтын менежерийн ажлуудтай өндөр нийцэж байна.',
  'strengths': ['Тоо баримттай үр дүн'],
  'improvements': ['Salesforce ур чадвар нэмэх'],
  'detected': {
    'skills': ['Excel', 'CRM'],
    'experience': ['Sales Manager — Nomin (2019-03–одоог хүртэл)'],
    'education': <String>[],
  },
  'suggestions': [
    {
      'key': 'headline',
      'field': 'headline',
      'label': 'Мэргэжлийн гарчиг',
      'value': 'Борлуулалтын менежер',
      'display': 'Борлуулалтын менежер',
      'applied': false,
    },
    {
      'key': 'skills',
      'field': 'skills',
      'label': 'Ур чадвар',
      'value': ['CRM'],
      'display': 'CRM',
      'applied': false,
    },
  ],
  'completeness': {'score': 40, 'complete': 2, 'total': 5, 'missing': []},
};

final _ai = CvAnalysis.fromJson(_aiJson);

const _unavailable = CvAnalysis(
  source: CvAnalysisSource.unavailable,
  summary: 'AI шинжилгээ одоогоор боломжгүй.',
  profileScore: 40,
  profileComplete: 2,
);

Future<MockCvRepository> _openResult(
  WidgetTester tester,
  CvAnalysis? analysis,
) async {
  final auth = await setUpApp();
  when(() => auth.hasSession).thenReturn(true);
  when(auth.me).thenAnswer(
    (_) async =>
        const AuthUser(id: 1, email: 'anu@example.com', role: 'seeker'),
  );
  final repo = MockCvRepository();
  getIt
    ..unregister<CvRepository>()
    ..registerSingleton<CvRepository>(repo);
  when(repo.load).thenAnswer((_) async => _data);
  when(repo.latestAnalysis).thenAnswer((_) async => analysis);
  await pumpApp(tester);
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .push(Routes.cvResult);
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('CvAnalysis parses the API result', () {
    expect(_ai.isAi, isTrue);
    expect(_ai.score, 86);
    expect(_ai.skills, ['Excel', 'CRM']);
    expect(_ai.pendingSuggestions.map((s) => s.key), ['headline', 'skills']);
    expect(_ai.profileScore, 40);
    final fallback = CvAnalysis.fromJson(const {
      'source': 'unavailable',
      'score': null,
      'summary': 'AI шинжилгээ одоогоор боломжгүй.',
    });
    expect(fallback.isAi, isFalse);
    expect(fallback.source, CvAnalysisSource.unavailable);
  });

  group('CvUploadCubit', () {
    late MockCvRepository repo;
    setUp(() {
      repo = MockCvRepository();
      when(
        () => repo.uploadResume(
          path: any(named: 'path'),
          fileName: any(named: 'fileName'),
        ),
      ).thenAnswer((_) async {});
      when(repo.load).thenAnswer((_) async => _data);
    });

    test('uploads, analyses, then shows the result', () async {
      when(repo.analyze).thenAnswer((_) async => _ai);
      final cubit = CvUploadCubit(repo);
      final phases = <CvUploadPhase>[];
      final sub = cubit.stream.listen((s) => phases.add(s.phase));
      await cubit.upload(path: '/tmp/cv.pdf', name: 'cv.pdf');
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(phases, [
        CvUploadPhase.uploading,
        CvUploadPhase.analyzing,
        CvUploadPhase.done,
      ]);
      expect(cubit.state.analysis, _ai);
      expect(cubit.state.data, _data);
      expect(cubit.fileName, 'cv.pdf');
      verify(repo.analyze).called(1);
    });

    test('a failed analysis keeps the file and can be retried', () async {
      when(repo.analyze).thenThrow(Exception('timeout'));
      final cubit = CvUploadCubit(repo);
      await cubit.upload(path: '/tmp/cv.pdf', name: 'cv.pdf');
      expect(cubit.state.phase, CvUploadPhase.done);
      expect(cubit.state.analysis, isNull);
      expect(cubit.state.analysisError, isNotNull);
      when(repo.analyze).thenAnswer((_) async => _ai);
      await cubit.analyze();
      expect(cubit.state.analysis, _ai);
      expect(cubit.state.analysisError, isNull);
    });

    test('a failed upload says why and skips the analysis', () async {
      when(
        () => repo.uploadResume(
          path: any(named: 'path'),
          fileName: any(named: 'fileName'),
        ),
      ).thenThrow(Exception('offline'));
      final cubit = CvUploadCubit(repo);
      await cubit.upload(path: '/tmp/cv.pdf', name: 'cv.pdf');
      expect(cubit.state.phase, CvUploadPhase.idle);
      expect(cubit.state.error, isNotNull);
      verifyNever(repo.analyze);
    });
  });

  testWidgets('result shows the AI analysis and applies picked suggestions', (
    tester,
  ) async {
    final repo = await _openResult(tester, _ai);
    when(() => repo.applySuggestions(any())).thenAnswer(
      (_) async => CvAnalysis.fromJson({
        ..._aiJson,
        'suggestions': [
          <String, dynamic>{
            ...(_aiJson['suggestions'] as List)[0] as Map<String, dynamic>,
            'applied': true,
          },
          (_aiJson['suggestions'] as List)[1] as Map<String, dynamic>,
        ],
      }),
    );

    // Opens on the real analysis.
    expect(find.text('AI дүн шинжилгээ'), findsOneWidget);
    expect(find.text('CV нийцлийн оноо'), findsOneWidget);
    expect(find.text('86'), findsOneWidget);
    expect(find.text('Тоо баримттай үр дүн'), findsOneWidget);
    expect(find.text('Salesforce ур чадвар нэмэх'), findsOneWidget);
    expect(find.text('ПРОФАЙЛЫН ОНОО'), findsNothing);

    // Untick the skills, save the headline only.
    final skills = find.byKey(const ValueKey('suggestion-skills'));
    await tester.ensureVisible(skills);
    await tester.pumpAndSettle();
    await tester.tap(skills);
    await tester.pumpAndSettle();
    final save = find.text('Сонгосныг профайлд хадгалах');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    verify(() => repo.applySuggestions(['headline'])).called(1);
    expect(find.byKey(const ValueKey('suggestion-headline')), findsNothing);
    expect(find.byKey(const ValueKey('suggestion-skills')), findsOneWidget);
  });

  testWidgets('without AI the result shows the labelled profile score', (
    tester,
  ) async {
    await _openResult(tester, _unavailable);
    // Not an AI analysis: the tab keeps its plain name and isn't opened.
    expect(find.text('AI дүн шинжилгээ'), findsNothing);
    await tester.tap(find.text('Дүн шинжилгээ'));
    await tester.pumpAndSettle();
    expect(find.text('ПРОФАЙЛЫН ОНОО'), findsOneWidget);
    expect(find.text('CV нийцлийн оноо'), findsNothing);
    expect(find.textContaining('AI үнэлгээ биш'), findsOneWidget);
    expect(find.text('AI шинжилгээ одоогоор боломжгүй.'), findsOneWidget);
  });

  testWidgets('AI шинэчлэх re-runs the analysis', (tester) async {
    final repo = await _openResult(tester, null);
    when(repo.analyze).thenAnswer((_) async => _ai);
    await tester.tap(find.text('AI шинэчлэх'));
    await tester.pumpAndSettle();
    verify(repo.analyze).called(1);
    expect(find.text('CV нийцлийн оноо'), findsOneWidget);
    expect(find.text('AI дүн шинжилгээ'), findsOneWidget);
  });
}
