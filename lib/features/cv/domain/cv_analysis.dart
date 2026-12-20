import 'package:equatable/equatable.dart';

/// Where an analysis came from: a real AI reading of the CV file, or an
/// honest "not available" (AI off, over budget or failed; or no text could
/// be read from the file). Only [ai] has a score.
enum CvAnalysisSource {
  ai,
  unavailable,
  unreadable;

  static CvAnalysisSource parse(String? value) => switch (value) {
    'ai' => ai,
    'unreadable' => unreadable,
    _ => unavailable,
  };
}

/// A profile field the AI read from the CV, saved only if the seeker picks it.
class CvSuggestion extends Equatable {
  const CvSuggestion({
    required this.key,
    required this.field,
    required this.label,
    required this.display,
    this.applied = false,
  });

  factory CvSuggestion.fromJson(Map<String, dynamic> json) => CvSuggestion(
    key: json['key'] as String,
    field: json['field'] as String? ?? '',
    label: json['label'] as String? ?? '',
    display: json['display'] as String? ?? '',
    applied: json['applied'] as bool? ?? false,
  );

  final String key;
  final String field;
  final String label;
  final String display;
  final bool applied;

  @override
  List<Object?> get props => [key, field, label, display, applied];
}

/// The API's analysis of the uploaded CV file (`profiles/me/cv-analysis/`).
class CvAnalysis extends Equatable {
  const CvAnalysis({
    required this.source,
    this.score,
    this.summary = '',
    this.strengths = const [],
    this.improvements = const [],
    this.skills = const [],
    this.experience = const [],
    this.education = const [],
    this.suggestions = const [],
    this.profileScore = 0,
    this.profileComplete = 0,
    this.profileTotal = 5,
  });

  factory CvAnalysis.fromJson(Map<String, dynamic> json) {
    List<String> strings(Object? v) =>
        (v as List? ?? const []).whereType<String>().toList();
    final detected = json['detected'] as Map<String, dynamic>? ?? const {};
    final completeness =
        json['completeness'] as Map<String, dynamic>? ?? const {};
    return CvAnalysis(
      source: CvAnalysisSource.parse(json['source'] as String?),
      score: json['score'] as int?,
      summary: json['summary'] as String? ?? '',
      strengths: strings(json['strengths']),
      improvements: strings(json['improvements']),
      skills: strings(detected['skills']),
      experience: strings(detected['experience']),
      education: strings(detected['education']),
      suggestions: (json['suggestions'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(CvSuggestion.fromJson)
          .toList(),
      profileScore: completeness['score'] as int? ?? 0,
      profileComplete: completeness['complete'] as int? ?? 0,
      profileTotal: completeness['total'] as int? ?? 5,
    );
  }

  final CvAnalysisSource source;

  /// The AI's 0-100 CV score; null unless [isAi].
  final int? score;
  final String summary;
  final List<String> strengths;
  final List<String> improvements;

  /// What the AI read from the CV.
  final List<String> skills;
  final List<String> experience;
  final List<String> education;
  final List<CvSuggestion> suggestions;

  /// Profile completeness (sections filled), shown when there's no AI score.
  final int profileScore;
  final int profileComplete;
  final int profileTotal;

  bool get isAi => source == CvAnalysisSource.ai && score != null;

  List<CvSuggestion> get pendingSuggestions =>
      suggestions.where((s) => !s.applied).toList();

  @override
  List<Object?> get props => [
    source,
    score,
    summary,
    strengths,
    improvements,
    skills,
    experience,
    education,
    suggestions,
    profileScore,
    profileComplete,
    profileTotal,
  ];
}
