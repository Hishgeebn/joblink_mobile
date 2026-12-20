import 'package:equatable/equatable.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/l10n/tr.dart';

class Company extends Equatable {
  const Company({
    required this.id,
    required this.name,
    this.logo,
    this.slug = '',
  });

  factory Company.fromJson(Map<String, dynamic>? json) => Company(
    id: json?['id'] as int? ?? 0,
    name: json?['name'] as String? ?? '',
    logo: json?['logo'] as String?,
    slug: json?['slug'] as String? ?? '',
  );

  final int id;
  final String name;
  final String? logo;
  final String slug;

  @override
  List<Object?> get props => [id, name, logo, slug];
}

Map<String, String> get companySizeLabels => trMap(_companySizeLabels);

const _companySizeLabels = {
  '1': '1 хүн',
  '2_10': '2–10 ажилтан',
  '11_50': '11–50 ажилтан',
  '51_200': '51–200 ажилтан',
  '201_500': '201–500 ажилтан',
  '501_1000': '501–1000 ажилтан',
  '1000_plus': '1000+ ажилтан',
};

/// `companies/{slug}/`: what the company tab shows.
class CompanyProfile extends Equatable {
  const CompanyProfile({
    required this.name,
    this.logo,
    this.cover,
    this.tagline = '',
    this.description = '',
    this.industry = '',
    this.size = '',
    this.foundedYear,
    this.openJobs = 0,
    this.address = '',
    this.email = '',
    this.phone = '',
    this.website = '',
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> j) {
    final address = j['address'] as String? ?? '';
    return CompanyProfile(
      name: j['name'] as String? ?? '',
      logo: j['logo'] as String?,
      cover: j['cover'] as String?,
      tagline: j['tagline'] as String? ?? '',
      description: j['description'] as String? ?? '',
      industry: j['industry'] as String? ?? '',
      size: j['size'] as String? ?? '',
      foundedYear: j['founded_year'] as int?,
      openJobs: j['open_jobs_count'] as int? ?? 0,
      address: address.isNotEmpty ? address : j['location'] as String? ?? '',
      email: j['email'] as String? ?? '',
      phone: j['phone'] as String? ?? '',
      website: j['website'] as String? ?? '',
    );
  }

  final String name;
  final String? logo;
  final String? cover;
  final String tagline;
  final String description;
  final String industry;
  final String size;
  final int? foundedYear;
  final int openJobs;
  final String address;
  final String email;
  final String phone;
  final String website;

  @override
  List<Object?> get props => [
    name,
    logo,
    cover,
    tagline,
    description,
    industry,
    size,
    foundedYear,
    openJobs,
    address,
    email,
    phone,
    website,
  ];
}

Map<String, String> get workloadLabels => trMap(_workloadLabels);

const _workloadLabels = {'gt_30': 'Бүтэн цаг', 'lt_30': 'Хагас цаг'};
Map<String, String> get locationTypeLabels => trMap(_locationTypeLabels);

const _locationTypeLabels = {
  'onsite': 'Оффис дээр',
  'remote': 'Зайнаас',
  'hybrid': 'Хосолсон',
};

/// Why a job seeker reports a job ad (`JobReport.Reason` on the API).
Map<String, String> get reportReasonLabels => trMap(_reportReasonLabels);

const _reportReasonLabels = {
  'scam': 'Залилан, луйвар',
  'misleading': 'Төөрөгдүүлэх мэдээлэл',
  'discriminatory': 'Ялгаварлан гадуурхсан',
  'wrong_salary': 'Цалингийн мэдээлэл буруу',
  'spam': 'Давхардсан, спам',
  'other': 'Бусад',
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
    this.isSaved = false,
    this.description = '',
    this.duties = '',
    this.requirements = '',
    this.benefits = '',
    this.pastDeadline = false,
    this.deadline,
    this.skills = const [],
    this.featured = false,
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
      isSaved: json['is_saved'] as bool? ?? false,
      description: json['description'] as String? ?? '',
      duties: json['duties'] as String? ?? '',
      requirements: json['requirements'] as String? ?? '',
      benefits: json['benefits'] as String? ?? '',
      pastDeadline: json['past_deadline'] as bool? ?? false,
      deadline: DateTime.tryParse(json['deadline'] as String? ?? ''),
      skills: [
        for (final s in json['skills'] as List? ?? const [])
          if (s is String) s else if (s is Map) '${s['name']}',
      ],
      featured: json['featured'] as bool? ?? false,
    );
  }

  Job withSaved(bool saved) => Job(
    id: id,
    title: title,
    company: company,
    jobType: jobType,
    budget: budget,
    rateMin: rateMin,
    rateMax: rateMax,
    location: location,
    locationType: locationType,
    workload: workload,
    publishedAt: publishedAt,
    isSaved: saved,
    description: description,
    duties: duties,
    requirements: requirements,
    benefits: benefits,
    pastDeadline: pastDeadline,
    deadline: deadline,
    skills: skills,
    featured: featured,
  );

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
  final bool isSaved;
  final String description;
  final String duties;
  final String requirements;
  final String benefits;
  final bool pastDeadline;

  /// Last day to apply, if the employer set one.
  final DateTime? deadline;

  /// Skill names the job asks for ("Шаардлагатай Ур Чадварууд").
  final List<String> skills;

  /// "Онцлох ажлын байр": a platform admin featured it.
  final bool featured;

  /// Posted in the last week.
  bool get isNew =>
      publishedAt != null && DateTime.now().difference(publishedAt!).inDays < 7;

  /// Closes within a week.
  bool get closingSoon =>
      deadline != null &&
      !pastDeadline &&
      deadline!.difference(DateTime.now()).inDays < 7;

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
    return tr('{0}{1} / цаг', [Fmt.money(rateMin!), max]);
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
    // Part of equality so a bookmark toggle is a new state the UI repaints.
    isSaved,
    pastDeadline,
    deadline,
    skills,
    featured,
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
