// lib/models/job.dart
class Job {
  int id;
  int employerId;
  String title;
  String requiredExperience;
  String description;
  String salary;
  String location;
  DateTime publishedAt;
  String status;

  Job({
    required this.id,
    required this.employerId,
    required this.title,
    required this.requiredExperience,
    required this.description,
    required this.salary,
    required this.location,
    required this.publishedAt,
    this.status = 'open',
  });

  factory Job.fromMap(Map<String, dynamic> m) {
    int asInt(dynamic v) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    DateTime asDate(dynamic v) {
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return Job(
      id: asInt(m['id']),
      employerId: asInt(m['employer_id']),
      title: (m['title'] ?? '') as String,
      requiredExperience: (m['required_experience'] ?? '') as String,
      description: (m['description'] ?? '') as String,
      salary: (m['salary'] ?? '').toString(),
      location: (m['location'] ?? '') as String,
      publishedAt: asDate(m['published_at']),
      status: (m['status'] ?? 'open') as String,
    );
  }
}
