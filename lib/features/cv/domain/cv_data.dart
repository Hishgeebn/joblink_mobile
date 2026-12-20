import 'package:equatable/equatable.dart';

import '../../../core/l10n/tr.dart';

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
    this.level = '',
    this.endYear,
  });

  factory CvEducation.fromJson(Map<String, dynamic> json) => CvEducation(
    school: json['school'] as String,
    fieldOfStudy: json['field_of_study'] as String? ?? '',
    level: json['level'] as String? ?? '',
    endYear: json['end_year'] as int?,
  );

  final String school;
  final String fieldOfStudy;

  /// A key of [educationLevels], or empty.
  final String level;
  final int? endYear;

  @override
  List<Object?> get props => [school, fieldOfStudy, level, endYear];
}

/// "Боловсролын зэрэг": the API's education levels and their labels.
/// The labels in the app's language; [educationLevelsMn] goes to the API.
Map<String, String> get educationLevels => trMap(educationLevelsMn);

const educationLevelsMn = {
  'secondary': 'Бүрэн дунд',
  'vocational': 'Мэргэжлийн',
  'bachelor': 'Бакалавр',
  'master': 'Магистр',
  'doctorate': 'Доктор',
};

/// "Таны карьерын түвшин" (Mongolian; show with [tr]): the design's five levels, each with the API's
/// coarser experience level (entry / intermediate / expert).
const careerLevels = [
  ('Анхан шат', 'entry'),
  ('Мэргэжилтэн', 'intermediate'),
  ('Ахлах мэргэжилтэн', 'expert'),
  ('Менежер', 'expert'),
  ('Захирал / Удирдах түвшин', 'expert'),
];

/// The parts of a CV the app checks for completeness.
enum CvSection {
  personal('Хувийн мэдээлэл'),
  experience('Ажлын туршлага'),
  education('Боловсрол'),
  skills('Ур чадвар'),
  achievements('Амжилт, үр дүн');

  const CvSection(this._label);
  final String _label;
  String get label => tr(_label);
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
    this.updatedAt,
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
  final DateTime? updatedAt;

  String get fullName =>
      [lastName, firstName].where((s) => s.isNotEmpty).join(' ');

  String get initials {
    final letters = [
      lastName,
      firstName,
    ].where((s) => s.isNotEmpty).map((s) => s[0]);
    return letters.join().toUpperCase();
  }

  /// A copy with the answers the chat has saved since loading.
  CvData copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? location,
    String? headline,
    List<String>? skills,
  }) => CvData(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email,
    phone: phone ?? this.phone,
    location: location ?? this.location,
    headline: headline ?? this.headline,
    bio: bio,
    experience: experience,
    education: education,
    skills: skills ?? this.skills,
    achievementCount: achievementCount,
    resumeUrl: resumeUrl,
    updatedAt: updatedAt,
  );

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
