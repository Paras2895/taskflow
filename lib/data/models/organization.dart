class Organization {
  final String id;
  final String name;
  final String createdAt;

  Organization({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: json['id'],
      name: json['name'],
      createdAt: json['created_at'],
    );
  }
}