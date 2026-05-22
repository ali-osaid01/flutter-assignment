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
        id: json['id'] as int,
        userId: json['userId'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };

  Course copyWith({int? id, int? userId, String? title, String? body}) => Course(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        body: body ?? this.body,
      );
}
