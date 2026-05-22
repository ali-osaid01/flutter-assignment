import 'package:flutter/foundation.dart';
import '../enums/course_state.dart';
import '../models/course.dart';
import '../services/course_service.dart';

class CourseController extends ChangeNotifier {
  final CourseService _service;

  CourseController({CourseService? service})
      : _service = service ?? CourseService();

  CourseState _state = CourseState.idle;
  List<Course> _courses = [];
  String? _errorMessage;

  CourseState get state => _state;
  List<Course> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == CourseState.loading;

  Future<void> loadCourses() async {
    _setState(CourseState.loading);
    try {
      _courses = await _service.fetchCourses();
      _setState(CourseState.success);
    } on Exception catch (e) {
      _errorMessage = e.toString();
      _setState(CourseState.error);
    }
  }

  Future<bool> addCourse({required String title, required String body}) async {
    _setState(CourseState.loading);
    try {
      final created = await _service.createCourse(title: title, body: body);
      // JSONPlaceholder always echoes id:101 for every POST — assign a locally
      // unique ID so multiple added courses can be distinguished and deleted independently.
      final maxId = _courses.isEmpty ? 100 : _courses.map((c) => c.id).reduce((a, b) => a > b ? a : b);
      _courses = [created.copyWith(id: maxId + 1), ..._courses];
      _setState(CourseState.success);
      return true;
    } on Exception catch (e) {
      _errorMessage = e.toString();
      _setState(CourseState.error);
      return false;
    }
  }

  Future<bool> updateCourse(Course updated) async {
    _setState(CourseState.loading);
    try {
      // IDs > 100 are locally-created; JSONPlaceholder has no record of them
      // and returns 500 on PUT, so skip the network call for those.
      final returned = updated.id > 100 ? updated : await _service.updateCourse(updated);
      final idx = _courses.indexWhere((c) => c.id == updated.id);
      if (idx != -1) {
        final mutable = List<Course>.from(_courses);
        mutable[idx] = returned;
        _courses = mutable;
      }
      _setState(CourseState.success);
      return true;
    } on Exception catch (e) {
      _errorMessage = e.toString();
      _setState(CourseState.error);
      return false;
    }
  }

  Future<bool> deleteCourse(int id) async {
    _setState(CourseState.loading);
    try {
      await _service.deleteCourse(id);
      _courses = _courses.where((c) => c.id != id).toList();
      _setState(CourseState.success);
      return true;
    } on Exception catch (e) {
      _errorMessage = e.toString();
      _setState(CourseState.error);
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setState(CourseState s) {
    _state = s;
    notifyListeners();
  }
}
