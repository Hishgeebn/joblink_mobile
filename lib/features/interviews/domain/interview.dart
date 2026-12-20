import 'package:equatable/equatable.dart';

import '../../jobs/domain/job.dart';
import '../../../core/l10n/tr.dart';

enum InterviewAnswer {
  accepted('accepted'),
  reschedule('reschedule'),
  declined('declined');

  const InterviewAnswer(this.value);
  final String value;

  static InterviewAnswer? parse(String? v) =>
      values.where((a) => a.value == v).firstOrNull;
}

Map<String, String> get modeLabels => trMap(_modeLabels);

const _modeLabels = {
  'online': 'Онлайн',
  'onsite': 'Биечлэн',
  'phone': 'Утсаар',
};

/// An interview as the applicant sees it (`SeekerInterviewSerializer`).
class Interview extends Equatable {
  const Interview({
    required this.id,
    required this.jobTitle,
    required this.company,
    this.job,
    required this.scheduledAt,
    required this.mode,
    required this.status,
    this.location = '',
    this.duration = 45,
    this.answer,
    this.note = '',
    this.createdAt,
  });

  factory Interview.fromJson(Map<String, dynamic> json) {
    final job = json['job'] as Map<String, dynamic>? ?? const {};
    return Interview(
      id: json['id'] as int,
      jobTitle: job['title'] as String? ?? '',
      company: Company.fromJson(job['company'] as Map<String, dynamic>?),
      job: job['id'] is int && job['title'] is String
          ? Job.fromJson(job)
          : null,
      scheduledAt: DateTime.parse(json['scheduled_at'] as String),
      mode: json['mode'] as String? ?? 'online',
      status: json['status'] as String? ?? 'scheduled',
      location: json['location'] as String? ?? '',
      duration: json['duration'] as int? ?? 45,
      answer: InterviewAnswer.parse(json['response'] as String?),
      note: json['response_note'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  final int id;
  final String jobTitle;
  final Company company;

  /// The job's place, work type and pay for the card (format with [Job.place],
  /// [Job.workloadLabel], [Job.salary]); null if the API sent no job.
  final Job? job;
  final DateTime scheduledAt;
  final String mode;
  final String status;
  final String location;
  final int duration;
  final InterviewAnswer? answer;
  final String note;
  final DateTime? createdAt;

  bool get isScheduled => status == 'scheduled';

  /// The applicant can still answer: scheduled and not started.
  bool get canAnswer => isScheduled && scheduledAt.isAfter(DateTime.now());

  /// Waiting for the applicant's answer.
  bool get isNew => canAnswer && answer == null;

  @override
  List<Object?> get props => [
    id,
    jobTitle,
    company,
    job,
    scheduledAt,
    mode,
    status,
    location,
    duration,
    answer,
    note,
    createdAt,
  ];
}
