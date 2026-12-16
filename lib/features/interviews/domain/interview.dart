import 'package:equatable/equatable.dart';

import '../../jobs/domain/job.dart';

enum InterviewAnswer {
  accepted('accepted'),
  reschedule('reschedule'),
  declined('declined');

  const InterviewAnswer(this.value);
  final String value;

  static InterviewAnswer? parse(String? v) =>
      values.where((a) => a.value == v).firstOrNull;
}

const modeLabels = {'online': 'Онлайн', 'onsite': 'Биечлэн', 'phone': 'Утсаар'};

/// An interview as the applicant sees it (`SeekerInterviewSerializer`).
class Interview extends Equatable {
  const Interview({
    required this.id,
    required this.jobTitle,
    required this.company,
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
