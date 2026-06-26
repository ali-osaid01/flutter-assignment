import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/course.dart';

class CourseLocalDatabaseException implements Exception {
  final String message;

  const CourseLocalDatabaseException(this.message);

  @override
  String toString() => message;
}

class CourseLocalDatabase {
  static const _coursesKey = 'cached_courses';
  static const _deletedCourseIdsKey = 'deleted_course_ids';
  static const _editedCourseIdsKey = 'edited_course_ids';

  Future<List<Course>> getCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final rawCourses = prefs.getString(_coursesKey);

    if (rawCourses == null || rawCourses.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawCourses) as List<dynamic>;
      return decoded
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object catch (e) {
      throw CourseLocalDatabaseException('Unable to read cached courses: $e');
    }
  }

  Future<void> saveCourses(List<Course> courses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      courses.map((course) => course.toJson()).toList(),
    );
    await prefs.setString(_coursesKey, encoded);
  }

  Future<Set<int>> getDeletedCourseIds() => _getIntSet(_deletedCourseIdsKey);

  Future<Set<int>> getEditedCourseIds() => _getIntSet(_editedCourseIdsKey);

  Future<void> upsertCourse(Course course, {bool trackEdit = false}) async {
    final courses = await getCourses();
    final index = courses.indexWhere((cached) => cached.id == course.id);

    if (index == -1) {
      courses.insert(0, course);
    } else {
      courses[index] = course;
    }

    await saveCourses(courses);

    if (trackEdit) {
      final editedIds = await getEditedCourseIds();
      editedIds.add(course.id);
      await _saveIntSet(_editedCourseIdsKey, editedIds);
    }
  }

  Future<void> deleteCourse(int id, {bool trackDeletion = false}) async {
    final courses = await getCourses();
    await saveCourses(courses.where((course) => course.id != id).toList());

    if (trackDeletion) {
      final deletedIds = await getDeletedCourseIds();
      deletedIds.add(id);
      await _saveIntSet(_deletedCourseIdsKey, deletedIds);

      final editedIds = await getEditedCourseIds();
      editedIds.remove(id);
      await _saveIntSet(_editedCourseIdsKey, editedIds);
    }
  }

  Future<Set<int>> _getIntSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList(key) ?? const <String>[];
    return values.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> _saveIntSet(String key, Set<int> values) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      values.map((value) => value.toString()).toList(),
    );
  }
}
