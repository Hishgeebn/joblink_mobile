import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.applicationId,
    this.interviewId,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as int,
        kind: json['kind'] as String,
        title: json['title'] as String,
        body: json['body'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
        isRead: json['is_read'] as bool? ?? false,
        applicationId: json['application'] as int?,
        interviewId: json['interview'] as int?,
      );

  final int id;
  final String kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final int? applicationId;
  final int? interviewId;

  bool get isInterview => kind.startsWith('interview_');

  AppNotification read() => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: true,
    applicationId: applicationId,
    interviewId: interviewId,
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    body,
    createdAt,
    isRead,
    applicationId,
    interviewId,
  ];
}
