import 'package:equatable/equatable.dart';

import '../../jobs/domain/job.dart';
import '../../../core/l10n/tr.dart';

/// Where an application is, in the order HR moves it.
const _order = ['new', 'reviewing', 'shortlisted', 'interview'];

enum ProgressState { done, current, waiting }

class ApplicationStep {
  const ApplicationStep(this.title, this.state, this.caption);

  final String title;
  final ProgressState state;
  final String caption;
}

class Application extends Equatable {
  const Application({
    required this.id,
    required this.jobTitle,
    required this.company,
    required this.status,
    required this.createdAt,
    this.score,
    this.jobId = 0,
    this.updatedAt,
    this.coverLetter = '',
    this.resumeUrl,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    final job = json['job'] as Map<String, dynamic>? ?? const {};
    final match = json['match'] as Map<String, dynamic>?;
    final profile = json['profile'] as Map<String, dynamic>?;
    return Application(
      id: json['id'] as int,
      jobTitle: job['title'] as String? ?? '',
      company: Company.fromJson(job['company'] as Map<String, dynamic>?),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      score: match?['score'] as int?,
      jobId: job['id'] as int? ?? 0,
      updatedAt: DateTime.tryParse(
        json['status_changed_at'] as String? ??
            json['updated_at'] as String? ??
            '',
      ),
      coverLetter: json['cover_letter'] as String? ?? '',
      resumeUrl: profile?['resume'] as String?,
    );
  }

  final int id;
  final String jobTitle;
  final Company company;
  final String status;
  final DateTime createdAt;
  final int? score;
  final int jobId;

  /// When the status last changed (falls back to the last edit).
  final DateTime? updatedAt;
  final String coverLetter;

  /// The CV file on the applicant's profile, if they uploaded one.
  final String? resumeUrl;

  bool get isClosed =>
      const {'hired', 'rejected', 'withdrawn'}.contains(status);

  /// HR has moved it on from "new" (the API keeps no separate "viewed" flag).
  bool get seen => status != 'new';

  String get statusLabel => switch (status) {
    'hired' => tr('Ажилд авсан'),
    'rejected' => tr('Татгалзсан'),
    'withdrawn' => tr('Буцаасан'),
    _ => tr('Идэвхтэй'),
  };

  /// Where HR has it, in a word or two ("Хянаж байна").
  String get stageLabel => switch (status) {
    'new' => tr('Илгээсэн'),
    'reviewing' => tr('Хянаж байна'),
    'shortlisted' => tr('Шалгарсан'),
    'interview' => tr('Ярилцлагад урьсан'),
    _ => statusLabel,
  };

  /// The five steps of the timeline.
  List<ApplicationStep> get steps {
    final pos = isClosed
        ? (status == 'withdrawn' ? -1 : 4)
        : _order.indexOf(status);
    final titles = [
      tr('Анкет илгээсэн'),
      tr('Хянаж эхэлсэн'),
      tr('Шалгарсан'),
      tr('Ярилцлага'),
      tr('Эцсийн шийдвэр'),
    ];
    return [
      for (var i = 0; i < titles.length; i++)
        if (status == 'withdrawn')
          ApplicationStep(
            titles[i],
            i == 0 ? ProgressState.done : ProgressState.waiting,
            i == 0 ? tr('Дууссан') : '—',
          )
        else if (i == 4 && pos == 4)
          ApplicationStep(titles[i], ProgressState.done, statusLabel)
        else if (i < pos || i == 0)
          ApplicationStep(titles[i], ProgressState.done, tr('Дууссан'))
        else if (i == pos)
          ApplicationStep(titles[i], ProgressState.current, tr('Явагдаж байна'))
        else
          ApplicationStep(
            titles[i],
            ProgressState.waiting,
            tr('Хүлээгдэж байна'),
          ),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    jobTitle,
    company,
    status,
    createdAt,
    score,
    jobId,
    updatedAt,
    coverLetter,
    resumeUrl,
  ];
}
