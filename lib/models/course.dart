class Course {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Course({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: _asInt(json['id']),
    userId: _asInt(json['userId']),
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
  };

  Course copyWith({int? id, int? userId, String? title, String? body}) =>
      Course(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        body: body ?? this.body,
      );

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
