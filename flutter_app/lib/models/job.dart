class Job {
  const Job({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  final int id;
  final int companyId;
  final String companyName;
  final String title;
  final String description;
  final DateTime createdAt;

  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'] as int,
    companyId: json['company_id'] as int,
    companyName: json['company_name'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
