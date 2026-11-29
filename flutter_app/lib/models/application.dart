class JobApplication {
  const JobApplication({
    required this.id,
    required this.jobId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.cvFilename,
    required this.createdAt,
  });

  final int id;
  final int jobId;
  final String firstName;
  final String lastName;
  final String email;
  final String cvFilename;
  final DateTime createdAt;

  factory JobApplication.fromJson(Map<String, dynamic> json) => JobApplication(
    id: json['id'] as int,
    jobId: json['job_id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    email: json['email'] as String,
    cvFilename: json['cv_filename'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
