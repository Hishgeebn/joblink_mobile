import 'package:equatable/equatable.dart';

import '../../../core/l10n/tr.dart';

/// The practice interview kinds the design offers (`kind` in the API).
enum PracticeKind {
  hr('hr', 'HR ярилцлага', 'Өөрийгөө танилцуулах, зан төлөв, туршлага.'),
  professional(
    'professional',
    'Мэргэжлийн ярилцлага',
    'Мэргэжлийн мэдлэг, ур чадвар, ажлын туршлага.',
  ),
  full(
    'full',
    'Бүрэн хэмжээний ярилцлага',
    'HR болон мэргэжлийн асуултыг хослуулсан симуляци.',
  );

  const PracticeKind(this.value, this._title, this._caption);
  final String value;
  final String _title;
  final String _caption;
  String get title => tr(_title);
  String get caption => tr(_caption);

  static PracticeKind? parse(String? v) =>
      values.where((k) => k.value == v).firstOrNull;
}

/// One question of a practice interview, with the answer and the coach's
/// note on it once answered.
class PracticeTurn extends Equatable {
  const PracticeTurn({
    required this.id,
    required this.number,
    required this.question,
    this.answer = '',
    this.feedback = '',
    this.aiFeedback = false,
    this.answered = false,
  });

  factory PracticeTurn.fromJson(Map<String, dynamic> json) => PracticeTurn(
    id: json['id'] as int,
    number: json['number'] as int,
    question: json['question'] as String? ?? '',
    answer: json['answer'] as String? ?? '',
    feedback: json['feedback'] as String? ?? '',
    aiFeedback: json['feedback_source'] == 'ai',
    answered: json['answered_at'] != null,
  );

  final int id;
  final int number;
  final String question;
  final String answer;
  final String feedback;

  /// The AI wrote [feedback]; otherwise it is general advice because the AI
  /// wasn't available (and says so).
  final bool aiFeedback;
  final bool answered;

  @override
  List<Object?> get props => [id, number, question, answer, feedback, answered];
}

/// A practice interview (`PracticeSessionSerializer`). The list endpoint
/// leaves out [turns] and the overall texts.
class PracticeSession extends Equatable {
  const PracticeSession({
    required this.id,
    required this.kind,
    required this.questionCount,
    this.answeredCount = 0,
    this.jobTitle = '',
    this.finished = false,
    this.startedAt,
    this.score,
    this.aiResult = false,
    this.summary = '',
    this.strengths = const [],
    this.improvements = const [],
    this.turns = const [],
    this.current,
  });

  factory PracticeSession.fromJson(Map<String, dynamic> json) {
    List<String> strings(Object? v) =>
        (v as List?)?.whereType<String>().toList() ?? const [];
    final current = json['current'] as Map<String, dynamic>?;
    return PracticeSession(
      id: json['id'] as int,
      kind: PracticeKind.parse(json['kind'] as String?) ?? PracticeKind.hr,
      questionCount: json['question_count'] as int? ?? 0,
      answeredCount: json['answered_count'] as int? ?? 0,
      jobTitle: json['job_title'] as String? ?? '',
      finished: json['status'] == 'finished',
      startedAt: DateTime.tryParse(json['started_at'] as String? ?? ''),
      score: json['score'] as int?,
      aiResult: json['feedback_source'] == 'ai',
      summary: json['summary'] as String? ?? '',
      strengths: strings(json['strengths']),
      improvements: strings(json['improvements']),
      turns: ((json['turns'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(PracticeTurn.fromJson)
          .toList(),
      current: current == null ? null : PracticeTurn.fromJson(current),
    );
  }

  final int id;
  final PracticeKind kind;
  final int questionCount;
  final int answeredCount;
  final String jobTitle;
  final bool finished;
  final DateTime? startedAt;

  /// 0-100, only ever from the AI: null when it couldn't review the answers.
  final int? score;
  final bool aiResult;
  final String summary;
  final List<String> strengths;
  final List<String> improvements;
  final List<PracticeTurn> turns;

  /// The question waiting for an answer.
  final PracticeTurn? current;

  @override
  List<Object?> get props => [
    id,
    finished,
    answeredCount,
    score,
    summary,
    turns,
    current,
  ];
}
