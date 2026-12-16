import 'package:equatable/equatable.dart';

import '../../../core/utils/formatters.dart';

class Company extends Equatable {
  const Company({required this.id, required this.name, this.logo});

  factory Company.fromJson(Map<String, dynamic>? json) => Company(
    id: json?['id'] as int? ?? 0,
    name: json?['name'] as String? ?? '',
    logo: json?['logo'] as String?,
  );

  final int id;
  final String name;
  final String? logo;

  @override
  List<Object?> get props => [id, name, logo];
}

const workloadLabels = {'gt_30': 'Бүтэн цаг', 'lt_30': 'Хагас цаг'};
const locationTypeLabels = {
  'onsite': 'Оффис дээр',
  'remote': 'Зайнаас',
  'hybrid': 'Хосолсон',
};

/// A job as the job lists show it (from `JobSerializer`).
class Job extends Equatable {
  const Job({
    required this.id,
    required this.title,
    required this.company,
    this.jobType = 'fixed',
    this.budget,
    this.rateMin,
    this.rateMax,
    this.location = '',
    this.locationType = '',
    this.workload = '',
    this.publishedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    num? n(String key) =>
        json[key] == null ? null : num.tryParse(json[key].toString());
    return Job(
      id: json['id'] as int,
      title: json['title'] as String,
      company: Company.fromJson(json['company'] as Map<String, dynamic>?),
      jobType: json['job_type'] as String? ?? 'fixed',
      budget: n('budget'),
      rateMin: n('hourly_rate_min'),
      rateMax: n('hourly_rate_max'),
      location: json['location'] as String? ?? '',
      locationType: json['location_type'] as String? ?? '',
      workload: json['workload'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
    );
  }

  final int id;
  final String title;
  final Company company;
  final String jobType;
  final num? budget;
  final num? rateMin;
  final num? rateMax;
  final String location;
  final String locationType;
  final String workload;
  final DateTime? publishedAt;

  /// The city, or "Зайнаас" and the like when no city is given.
  String get place =>
      location.isNotEmpty ? location : (locationTypeLabels[locationType] ?? '');

  String get workloadLabel => workloadLabels[workload] ?? '';

  /// Empty when the employer hides the pay (the API leaves it out).
  String get salary {
    if (jobType == 'fixed') return budget == null ? '' : Fmt.money(budget!);
    if (rateMin == null) return '';
    final max = rateMax == null
        ? ''
        : '–${Fmt.money(rateMax!).replaceFirst('₮', '')}';
    return '${Fmt.money(rateMin!)}$max / цаг';
  }

  @override
  List<Object?> get props => [
    id,
    title,
    company,
    jobType,
    budget,
    rateMin,
    rateMax,
    location,
    locationType,
    workload,
    publishedAt,
  ];
}

/// One entry of `jobs/recommended/`: a job and how well it fits.
class MatchedJob extends Equatable {
  const MatchedJob({required this.job, required this.score, this.summary = ''});

  factory MatchedJob.fromJson(Map<String, dynamic> json) => MatchedJob(
    job: Job.fromJson(json['job'] as Map<String, dynamic>),
    score: json['score'] as int,
    summary: json['summary'] as String? ?? '',
  );

  final Job job;
  final int score;
  final String summary;

  @override
  List<Object?> get props => [job, score, summary];
}
