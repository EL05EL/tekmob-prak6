class Report {
  final int? id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String photoPath;
  final DateTime createdAt;

  Report({
    this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.photoPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'photoPath': photoPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      photoPath: map['photoPath'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
