import '../../applications/data/application_repository.dart';
import '../../cv/data/cv_repository.dart';
import '../../cv/domain/cv_data.dart';
import '../../interviews/data/interview_repository.dart';
import '../../interviews/data/practice_repository.dart';
import '../../jobs/data/jobs_repository.dart';
import '../../notifications/data/notification_repository.dart';

/// The numbers on the home screen.
class HomeSummary {
  const HomeSummary({
    required this.cv,
    required this.matchingJobs,
    required this.newInvitations,
    required this.applications,
    required this.unread,
    this.practiceDone,
  });

  final CvData cv;
  final int matchingJobs;

  /// Interviews waiting for the applicant's answer.
  final int newInvitations;
  final int applications;
  final int unread;

  /// Finished AI practice interviews; null if they couldn't be counted.
  final int? practiceDone;

  /// The profile CV, plus the uploaded file if there is one.
  int get cvCount => 1 + (cv.resumeUrl == null ? 0 : 1);
}

class HomeRepository {
  HomeRepository(
    this._cv,
    this._jobs,
    this._interviews,
    this._applications,
    this._notifications,
    this._practice,
  );

  final CvRepository _cv;
  final JobsRepository _jobs;
  final InterviewRepository _interviews;
  final ApplicationRepository _applications;
  final NotificationRepository _notifications;
  final PracticeRepository _practice;

  Future<HomeSummary> load() async {
    final (cv, jobs, interviews, applications, unread, practice) = await (
      _cv.load(),
      _jobs.recommended(),
      _interviews.mine(),
      _applications.mine(),
      _notifications.unreadCount(),
      // A side number: the home screen shouldn't fail over it.
      _practice.finishedCount().then<int?>((n) => n, onError: (_) => null),
    ).wait;
    return HomeSummary(
      cv: cv,
      matchingJobs: jobs.count,
      newInvitations: interviews.where((i) => i.isNew).length,
      applications: applications.count,
      unread: unread,
      practiceDone: practice,
    );
  }
}
