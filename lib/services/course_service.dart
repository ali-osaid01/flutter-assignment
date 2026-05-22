import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseServiceException implements Exception {
  final String message;
  const CourseServiceException(this.message);
  @override
  String toString() => message;
}

class CourseService {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';

  final http.Client _client;
  CourseService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Course>> fetchCourses() async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/posts'))
        .timeout(const Duration(seconds: 10));
    _assertOk(response);
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => Course.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Course> createCourse({required String title, required String body}) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({'title': title, 'body': body, 'userId': 1}),
        )
        .timeout(const Duration(seconds: 10));
    _assertOk(response);
    return Course.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Course> updateCourse(Course course) async {
    final payload = course.toJson()..['id'] = course.id;
    final response = await _client
        .put(
          Uri.parse('$_baseUrl/posts/${course.id}'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));
    _assertOk(response);
    return Course.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteCourse(int id) async {
    final response = await _client
        .delete(Uri.parse('$_baseUrl/posts/$id'))
        .timeout(const Duration(seconds: 10));
    _assertOk(response);
  }

  void _assertOk(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CourseServiceException(
        'Server error ${response.statusCode}: ${response.reasonPhrase}',
      );
    }
  }
}
