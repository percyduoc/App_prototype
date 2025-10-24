import '../models/job.dart';
import '../models/user.dart';
import '../models/application.dart';
import '../models/review.dart';

class MockApi {
  int _jobId = 0;
  int _appId = 0;
  int _reviewId = 0;

  List<UserModel> users = [];
  List<Job> jobs = [];
  List<ApplicationModel> applications = [];
  List<ReviewModel> reviews = [];

  Future<UserModel?> login(String email) async {
    return users.firstWhere(
      (u) => u.email == email,
      orElse: () => UserModel(
        id: '-1',
        name: '',
        email: '',
        role: '',
      ), // Cambié -1 a '-1'
    );
  }

  Future<Job> publishJob(
    int employerId,
    String title,
    String exp,
    String desc,
    String salary,
    String location,
  ) async {
    final j = Job(
      id: _jobId++,
      employerId: employerId,
      title: title,
      requiredExperience: exp,
      description: desc,
      salary: salary,
      location: location,
      publishedAt: DateTime.now(),
    );
    jobs.add(j);
    return j;
  }

  Future<List<Job>> listJobs() async => jobs.reversed.toList();

  // OBTENER TRABAJO POR ID
  Future<Job?> getJob(int id) async => jobs.firstWhere(
    (j) => j.id == id,
    orElse: () => Job(
      id: -1,
      employerId: -1,
      title: '',
      requiredExperience: '',
      description: '',
      salary: '',
      location: '',
      publishedAt: DateTime.now(),
    ),
  );

  // APLICAR A TRABAJO
  Future<ApplicationModel> applyToJob(
    int jobId,
    int workerId,
    String cover,
  ) async {
    final app = ApplicationModel(
      id: _appId++,
      jobId: jobId,
      workerId: workerId,
      coverLetter: cover,
      status: 'applied',
      appliedAt: DateTime.now(),
    );
    applications.add(app);
    return app;
  }

  // LISTAR POSTULANTES
  Future<List<ApplicationModel>> getApplicants(int jobId) async =>
      applications.where((a) => a.jobId == jobId).toList();

  Future<void> acceptApplicant(int applicationId) async {
    final a = applications.firstWhere((x) => x.id == applicationId);
    a.status = 'accepted';
  }

  Future<ReviewModel> publishReview(
    int fromUserId,
    int toUserId,
    int rating,
    String text,
  ) async {
    final r = ReviewModel(
      id: _reviewId++,
      fromUserId: fromUserId,
      toUserId: toUserId,
      rating: rating,
      text: text,
      createdAt: DateTime.now(),
    );
    reviews.add(r);
    return r;
  }

  Future<List<ReviewModel>> getReviewsForUser(int userId) async =>
      reviews.where((r) => r.toUserId == userId).toList();
}
