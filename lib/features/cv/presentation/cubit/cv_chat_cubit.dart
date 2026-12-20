import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/cv_repository.dart';
import '../../domain/cv_chat.dart';
import '../../domain/cv_data.dart';
import '../../../../core/l10n/tr.dart';

class CvChatState extends Equatable {
  const CvChatState({
    required this.steps,
    this.index = 0,
    this.messages = const [],
    this.data = const CvData(),
    this.saving = false,
    this.error,
    this.done = false,
  });

  /// The questions this chat asks (all of them, or only the missing ones).
  final List<CvStep> steps;
  final int index;
  final List<ChatMessage> messages;

  /// What the profile already holds, to prefill the forms.
  final CvData data;
  final bool saving;
  final String? error;
  final bool done;

  CvStep? get step => done || index >= steps.length ? null : steps[index];

  /// Position of the current question among all seven, for "n/7".
  int get stepNumber => (step ?? CvStep.skills).index + 1;

  CvChatState copyWith({
    int? index,
    List<ChatMessage>? messages,
    CvData? data,
    bool? saving,
    String? error,
    bool clearError = false,
    bool? done,
  }) => CvChatState(
    steps: steps,
    index: index ?? this.index,
    messages: messages ?? this.messages,
    data: data ?? this.data,
    saving: saving ?? this.saving,
    error: clearError ? null : error ?? this.error,
    done: done ?? this.done,
  );

  @override
  List<Object?> get props => [
    steps,
    index,
    messages,
    data,
    saving,
    error,
    done,
  ];
}

/// A scripted chat: fixed questions whose answers are saved to the profile
/// as they come in.
class CvChatCubit extends Cubit<CvChatState> {
  CvChatCubit(this._repository, {List<CvStep>? steps})
    : super(
        CvChatState(
          steps: steps == null || steps.isEmpty ? CvStep.values : steps,
        ),
      );

  final CvRepository _repository;

  static const _finished = 'Баярлалаа! Таны CV-ийн мэдээлэл бүрдлээ.';

  Future<void> start() async {
    _ask(state.steps.first);
    try {
      final data = await _repository.load();
      // The chat may have been left while the profile loaded.
      if (!isClosed) emit(state.copyWith(data: data));
    } catch (_) {
      // Prefilling is a nicety; the questions work without it.
    }
  }

  void _ask(CvStep step) => emit(
    state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(ChatAuthor.assistant, step.question),
      ],
    ),
  );

  /// Saves an answer, echoes it as the user's message and moves on.
  /// [skipExperience] jumps past the experience form ("no experience").
  Future<void> _answer(
    String echo,
    Future<void> Function() save, {
    CvData Function(CvData)? update,
    bool skipExperience = false,
  }) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearError: true));
    try {
      await save();
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(saving: false, error: ApiException.from(e).message),
        );
      }
      return;
    }
    if (isClosed) return;
    var next = state.index + 1;
    if (skipExperience &&
        next < state.steps.length &&
        state.steps[next] == CvStep.experience) {
      next++;
    }
    final messages = [...state.messages, ChatMessage(ChatAuthor.user, echo)];
    final data = update?.call(state.data) ?? state.data;
    if (next >= state.steps.length) {
      emit(
        state.copyWith(
          saving: false,
          index: next,
          data: data,
          messages: [
            ...messages,
            ChatMessage(ChatAuthor.assistant, tr(_finished)),
          ],
          done: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        saving: false,
        index: next,
        data: data,
        messages: messages,
      ),
    );
    _ask(state.steps[next]);
  }

  /// "Билгүүний Анужин": the last word is the given name, the rest the
  /// surname (Mongolian order).
  Future<void> answerName(String text) {
    final words = text.trim().split(RegExp(r'\s+'));
    final first = words.last;
    final last = words.length > 1
        ? words.sublist(0, words.length - 1).join(' ')
        : '';
    return _answer(
      text.trim(),
      () => _repository.saveName(firstName: first, lastName: last),
      // Labels the user's bubbles from now on.
      update: (d) => d.copyWith(firstName: first, lastName: last),
    );
  }

  Future<void> answerContact({
    required String phone,
    required String location,
  }) => _answer(
    '$phone · $location',
    () => _repository.saveContact(phone: phone, location: location),
    update: (d) => d.copyWith(phone: phone, location: location),
  );

  /// [level] is one of [careerLevels]' labels, if picked.
  Future<void> answerCareer(String direction, {String? level}) => _answer(
    [direction, ?level].join(' · '),
    () => _repository.saveCareer(
      direction,
      experienceLevel: careerLevels.where((l) => l.$1 == level).firstOrNull?.$2,
    ),
    update: (d) => d.copyWith(headline: direction),
  );

  Future<void> answerHasExperience(bool yes) =>
      _answer(yes ? tr('Тийм') : tr('Үгүй'), () async {}, skipExperience: !yes);

  Future<void> answerExperience(CvExperience e) =>
      _answer('${e.title}, ${e.company}', () => _repository.addExperience(e));

  Future<void> answerEducation(CvEducation e) => _answer(
    [e.school, if (e.fieldOfStudy.isNotEmpty) e.fieldOfStudy].join(', '),
    () => _repository.addEducation(e),
  );

  /// Comma-separated; added to the skills already on the profile.
  Future<void> answerSkills(String text) {
    final typed = text
        .split(RegExp(r'[,،;\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (typed.isEmpty) return Future.value();
    final skills = {...state.data.skills, ...typed}.toList();
    return _answer(
      typed.join(', '),
      () => _repository.saveSkills(skills),
      update: (d) => d.copyWith(skills: skills),
    );
  }
}
