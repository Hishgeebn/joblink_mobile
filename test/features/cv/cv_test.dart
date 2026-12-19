import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:joblink/app/routes.dart';
import 'package:joblink/core/di/injection.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';
import 'package:joblink/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:joblink/features/cv/data/cv_repository.dart';
import 'package:joblink/features/cv/domain/cv_chat.dart';
import 'package:joblink/features/cv/domain/cv_data.dart';
import 'package:joblink/features/cv/presentation/cubit/cv_chat_cubit.dart';

import '../../helpers.dart';

class MockCvRepository extends Mock implements CvRepository {}

const _full = CvData(
  firstName: 'Анужин',
  lastName: 'Билгүүний',
  email: 'anu@example.com',
  phone: '99112233',
  location: 'Улаанбаатар',
  headline: 'Борлуулалт',
  experience: [],
  education: [CvEducation(school: 'МУИС')],
  skills: ['Excel'],
);

void main() {
  setUpAll(() {
    registerFallbackValue(const CvEducation(school: ''));
    registerFallbackValue(
      CvExperience(title: '', company: '', start: DateTime(2020)),
    );
  });

  group('CvData', () {
    test('score counts complete sections', () {
      expect(const CvData().score, 0);
      expect(_full.completeCount, 3); // personal, education, skills
      expect(_full.score, 60);
      expect(_full.initials, 'БА');
    });

    test('missingFrom asks only what is missing', () {
      expect(CvStep.missingFrom(const CvData()), CvStep.values);
      expect(CvStep.missingFrom(_full), [
        CvStep.hasExperience,
        CvStep.experience,
      ]);
    });
  });

  group('CvChatCubit', () {
    late MockCvRepository repo;
    setUp(() {
      repo = MockCvRepository();
      when(repo.load).thenAnswer((_) async => _full);
      when(
        () => repo.saveName(
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
        ),
      ).thenAnswer((_) async {});
      when(() => repo.saveSkills(any())).thenAnswer((_) async {});
      when(() => repo.addEducation(any())).thenAnswer((_) async {});
    });

    test('splits a Mongolian name: the last word is the given name', () async {
      final cubit = CvChatCubit(repo)..start();
      await cubit.answerName('Билгүүний Анужин');
      verify(() => repo.saveName(firstName: 'Анужин', lastName: 'Билгүүний'))
          .called(1);
      expect(cubit.state.step, CvStep.contact);
      expect(cubit.state.messages.map((m) => m.author), [
        ChatAuthor.assistant,
        ChatAuthor.user,
        ChatAuthor.assistant,
      ]);
    });

    test('"no experience" skips the experience form', () async {
      final cubit = CvChatCubit(
        repo,
        steps: [CvStep.hasExperience, CvStep.experience, CvStep.education],
      );
      await cubit.start();
      await cubit.answerHasExperience(false);
      expect(cubit.state.step, CvStep.education);
    });

    test('skills merge with the profile and finish the chat', () async {
      final cubit = CvChatCubit(repo, steps: [CvStep.skills]);
      await cubit.start();
      await cubit.answerSkills('CRM, Excel,  Англи хэл');
      verify(() => repo.saveSkills(['Excel', 'CRM', 'Англи хэл'])).called(1);
      expect(cubit.state.done, isTrue);
    });

    test('career saves the direction with the API experience level', () async {
      when(
        () => repo.saveCareer(
          any(),
          experienceLevel: any(named: 'experienceLevel'),
        ),
      ).thenAnswer((_) async {});
      final cubit = CvChatCubit(repo, steps: [CvStep.career, CvStep.skills]);
      await cubit.start();
      await cubit.answerCareer('IT', level: 'Менежер');
      verify(() => repo.saveCareer('IT', experienceLevel: 'expert')).called(1);
      expect(cubit.state.messages[1].text, 'IT · Менежер');
      expect(cubit.state.step, CvStep.skills);
    });

    test('the answered name labels the user bubbles', () async {
      when(repo.load).thenAnswer((_) async => const CvData());
      final cubit = CvChatCubit(repo);
      await cubit.start();
      await cubit.answerName('Билгүүний Анужин');
      expect(cubit.state.data.firstName, 'Анужин');
    });

    test('a profile loading after the chat closed is ignored', () async {
      final cubit = CvChatCubit(repo);
      final started = cubit.start();
      await cubit.close();
      await expectLater(started, completes);
    });

    test('a failed save keeps the question and shows the error', () async {
      when(() => repo.saveSkills(any()))
          .thenThrow(DioException(requestOptions: RequestOptions()));
      final cubit = CvChatCubit(repo, steps: [CvStep.skills]);
      await cubit.start();
      await cubit.answerSkills('CRM');
      expect(cubit.state.step, CvStep.skills);
      expect(cubit.state.error, contains('Сервертэй холбогдож чадсангүй'));
    });
  });

  testWidgets('chat walks the questions and opens the CV preview', (
    tester,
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
    var data = const CvData(email: 'anu@example.com');
    when(repo.load).thenAnswer((_) async => data);
    when(
      () => repo.saveName(
        firstName: any(named: 'firstName'),
        lastName: any(named: 'lastName'),
      ),
    ).thenAnswer(
      (_) async => data = CvData(
        email: data.email,
        firstName: 'Анужин',
        lastName: 'Билгүүний',
      ),
    );
    when(
      () => repo.saveContact(
        phone: any(named: 'phone'),
        location: any(named: 'location'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repo.saveCareer(
        any(),
        experienceLevel: any(named: 'experienceLevel'),
      ),
    ).thenAnswer((_) async {});
    when(() => repo.addEducation(any())).thenAnswer((_) async {});
    when(() => repo.saveSkills(any())).thenAnswer((_) async {});

    await pumpApp(tester);
    expect(getIt<AuthCubit>().state.isAuthenticated, isTrue);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push(Routes.cvChat);
    await tester.pumpAndSettle();

    Future<void> send(String text) async {
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.byType(InkWell).last); // send
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('Таны овог, нэр хэн бэ?'), findsOneWidget);
    expect(find.text('1/7'), findsOneWidget);
    await send('Билгүүний Анужин');

    expect(find.text('Утасны дугаар'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '99112233');
    await tester.enterText(find.byType(TextFormField).last, 'Улаанбаатар');
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    verify(() => repo.saveContact(phone: '99112233', location: 'Улаанбаатар'))
        .called(1);

    await tester.tap(find.text('Борлуулалт'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Мэргэжилтэн'));
    await tester.tap(find.text('Мэргэжилтэн'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Үргэлжлүүлэх'));
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    verify(() => repo.saveCareer('Борлуулалт', experienceLevel: 'intermediate'))
        .called(1);

    await tester.tap(find.text('Үгүй'));
    await tester.pumpAndSettle();

    expect(find.text('Сургуулийн нэр'), findsWidgets);
    await tester.enterText(find.byType(TextFormField).first, 'МУИС');
    await tester.ensureVisible(find.text('Үргэлжлүүлэх'));
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Төгссөн оноо оруулна уу.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '2020');
    await tester.ensureVisible(find.text('Үргэлжлүүлэх'));
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    verify(
      () => repo.addEducation(const CvEducation(school: 'МУИС', endYear: 2020)),
    ).called(1);
    expect(find.text('7/7'), findsOneWidget);

    expect(find.text('Таны ур чадваруудаас сонгоно уу.'), findsOneWidget);
    await tester.ensureVisible(find.text('Excel'));
    await tester.tap(find.text('Excel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Үргэлжлүүлэх'));
    await tester.tap(find.text('Үргэлжлүүлэх'));
    await tester.pumpAndSettle();
    verify(() => repo.saveSkills(['Excel'])).called(1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('CV батлах'), findsOneWidget);
    expect(find.text('Урьдчилж харах'), findsOneWidget);
  });
}
