class ApplicationModel {
  final int id;
  final int? jobId;            // id del trabajo (mock o BD)
  final int? workerId;         // id del trabajador (mock o BD)
  String status;               // ← mutable para poder cambiar a 'accepted'
  final DateTime? appliedAt;

  // opcionales para la UI / joins
  final String? jobTitle;
  final String? jobLocation;
  final String? workerName;
  final String? workerEmail;

  final String? coverLetter;   // carta del postulado (opcional)

  ApplicationModel({
    required this.id,
    this.jobId,
    this.workerId,
    required this.status,
    this.appliedAt,
    this.jobTitle,
    this.jobLocation,
    this.workerName,
    this.workerEmail,
    this.coverLetter,
  });

  factory ApplicationModel.fromMap(Map<String, dynamic> m) {
    return ApplicationModel(
      id: m['id'] as int,
      jobId: m['job_id'] as int?,
      workerId: m['worker_id'] as int?,
      status: (m['status'] as String?) ?? 'applied',
      appliedAt: m['applied_at'] != null
          ? DateTime.tryParse(m['applied_at'])
          : null,
      jobTitle: m['jobs']?['title'] as String?,
      jobLocation: m['jobs']?['location'] as String?,
      workerName: m['users']?['name'] as String?,
      workerEmail: m['users']?['email'] as String?,
      coverLetter: m['cover_letter'] as String?,
    );
  }

  ApplicationModel copyWith({
    int? id,
    int? jobId,
    int? workerId,
    String? status,
    DateTime? appliedAt,
    String? jobTitle,
    String? jobLocation,
    String? workerName,
    String? workerEmail,
    String? coverLetter,
  }) {
    return ApplicationModel(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      workerId: workerId ?? this.workerId,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      jobTitle: jobTitle ?? this.jobTitle,
      jobLocation: jobLocation ?? this.jobLocation,
      workerName: workerName ?? this.workerName,
      workerEmail: workerEmail ?? this.workerEmail,
      coverLetter: coverLetter ?? this.coverLetter,
    );
  }
}
