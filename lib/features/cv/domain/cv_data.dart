import 'package:equatable/equatable.dart';

class CvExperience extends Equatable {
  const CvExperience({
    required this.title,
    required this.company,
    required this.start,
    this.end,
    this.isCurrent = false,
    this.description = '',
  });

  factory CvExperience.fromJson(Map<String, dynamic> json) => CvExperience(
    title: json['title'] as String,
    company: json['company'] as String,
    start: DateTime.parse(json['start_date'] as String),
    end: json['end_date'] == null
        ? null
        : DateTime.parse(json['end_date'] as String),
    isCurrent: json['is_current'] as bool? ?? false,
    description: json['description'] as String? ?? '',
  );

  final String title;
  final String company;
  final DateTime start;
  final DateTime? end;
  final bool isCurrent;
  final String description;

  @override
  List<Object?> get props => [
    title,
    company,
    start,
    end,
    isCurrent,
    description,
  ];
}

class CvEducation extends Equatable {
  const CvEducation({
    required this.school,
    this.fieldOfStudy = '',
    this.endYear,
  });

  factory CvEducation.fromJson(Map<String, dynamic> json) => CvEducation(
    school: json['school'] as String,
    fieldOfStudy: json['field_of_study'] as String? ?? '',
    endYear: json['end_year'] as int?,
  );

  final String school;
  final String fieldOfStudy;
  final int? endYear;

  @override
  List<Object?> get props => [school, fieldOfStudy, endYear];
}

/// The parts of a CV the app checks for completeness.
enum CvSection {
  personal('Хувийн мэдээлэл'),
  experience('Ажлын туршлага'),
  education('Боловсрол'),
  skills('Ур чадвар'),
  achievements('Амжилт, үр дүн');

  const CvSection(this.label);
  final String label;
}

/// Everything the CV screens show, from `auth/me/` and `profiles/me/`.
class CvData extends Equatable {
  const CvData({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.headline = '',
    this.bio = '',
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.achievementCount = 0,
    this.resumeUrl,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String location;
  final String headline;
  final String bio;
  final List<CvExperience> experience;
  final List<CvEducation> education;
  final List<String> skills;
  final int achievementCount;
  final String? resumeUrl;

  String get fullName =>
      [lastName, firstName].where((s) => s.isNotEmpty).join(' ');

  String get initials {
    final letters = [
      lastName,
      firstName,
    ].where((s) => s.isNotEmpty).map((s) => s[0]);
    return letters.join().toUpperCase();
  }

  bool isComplete(CvSection section) => switch (section) {
    CvSection.personal =>
      firstName.isNotEmpty && phone.isNotEmpty && location.isNotEmpty,
    CvSection.experience => experience.isNotEmpty,
    CvSection.education => education.isNotEmpty,
    CvSection.skills => skills.isNotEmpty,
    CvSection.achievements => achievementCount > 0,
  };

  int get completeCount => CvSection.values.where(isComplete).length;

  /// 0-100: an equal share for each complete section. Not an AI score.
  int get score => (completeCount * 100 / CvSection.values.length).round();

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    email,
    phone,
    location,
    headline,
    bio,
    experience,
    education,
    skills,
    achievementCount,
    resumeUrl,
  ];
}

/// One entry of `jobs/recommended/`.
class RecommendedJob extends Equatable {
  const RecommendedJob({
    required this.id,
    required this.title,
    required this.company,
    required this.score,
    required this.summary,
  });

  factory RecommendedJob.fromJson(Map<String, dynamic> json) {
    final job = json['job'] as Map<String, dynamic>;
    final company = job['company'] as Map<String, dynamic>?;
    return RecommendedJob(
      id: job['id'] as int,
      title: job['title'] as String,
      company: company?['name'] as String? ?? '',
      score: json['score'] as int,
      summary: json['summary'] as String? ?? '',
    );
  }

  final int id;
  final String title;
  final String company;
  final int score;
  final String summary;

  @override
  List<Object?> get props => [id, title, company, score, summary];
}
