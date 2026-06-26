import 'package:flutter/foundation.dart';
import '../enums/course_state.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseController extends ChangeNotifier {
  final CourseRepository _repository;

  CourseController({CourseRepository? repository})
    : _repository = repository ?? CourseRepository();

  CourseState _state = CourseState.idle;
  List<Course> _courses = [];
  String? _errorMessage;
  String? _statusMessage;
  String _searchQuery = '';
  bool _isFromCache = false;
  bool _isMutating = false;

  CourseState get state => _state;
  List<Course> get courses => List.unmodifiable(_courses);
  List<Course> get filteredCourses {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return courses;

    return _courses
        .where((course) {
          return course.title.toLowerCase().contains(query) ||
              course.body.toLowerCase().contains(query) ||
              course.id.toString().contains(query) ||
              course.userId.toString().contains(query);
        })
        .toList(growable: false);
  }

  String? get errorMessage => _errorMessage;
  String? get statusMessage => _statusMessage;
  String get searchQuery => _searchQuery;
  bool get isFromCache => _isFromCache;
  bool get hasSearchQuery => _searchQuery.trim().isNotEmpty;
  bool get isLoading => _state == CourseState.loading || _isMutating;

  Future<void> loadCourses({bool showLoader = true}) async {
    if (showLoader || _courses.isEmpty) {
      _setState(CourseState.loading);
    }

    try {
      final result = await _repository.getCourses();
      _courses = result.courses;
      _isFromCache = result.isFromCache;
      _statusMessage = result.message;
      _errorMessage = null;
      _setListState();
    } on Exception catch (e) {
      _statusMessage = null;
      _errorMessage = e.toString();
      _setState(CourseState.error);
    }
  }

  Future<bool> addCourse({required String title, required String body}) async {
    _setState(CourseState.loading);
    try {
      final created = await _repository.createCourse(title: title, body: body);
      _courses = [
        created,
        ..._courses.where((course) => course.id != created.id),
      ];
      _isFromCache = false;
      _statusMessage = null;
      _errorMessage = null;
      _setListState();
      return true;
    } on Exception catch (e) {
      _statusMessage = null;
      _errorMessage = e.toString();
      _setState(CourseState.error);
      return false;
    }
  }

  Future<bool> updateCourse(Course updated) async {
    final previousCourses = List<Course>.from(_courses);
    final idx = _courses.indexWhere((c) => c.id == updated.id);

    if (idx != -1) {
      final optimistic = List<Course>.from(_courses);
      optimistic[idx] = updated;
      _courses = optimistic;
      _statusMessage = 'Saving changes...';
      _isMutating = true;
      _setListState();
    } else {
      _setState(CourseState.loading);
    }

    try {
      final returned = await _repository.updateCourse(updated);
      final currentIdx = _courses.indexWhere((c) => c.id == updated.id);
      if (currentIdx != -1) {
        final mutable = List<Course>.from(_courses);
        mutable[currentIdx] = returned;
        _courses = mutable;
      }
      _statusMessage = null;
      _errorMessage = null;
      _isMutating = false;
      _setListState();
      return true;
    } on Exception catch (e) {
      _courses = previousCourses;
      _statusMessage = null;
      _errorMessage = e.toString();
      _isMutating = false;
      _setState(CourseState.error);
      return false;
    }
  }

  Future<bool> deleteCourse(Course course) async {
    final previousCourses = List<Course>.from(_courses);
    _courses = _courses.where((c) => c.id != course.id).toList();
    _statusMessage = 'Deleting course...';
    _isMutating = true;
    _setListState();

    try {
      await _repository.deleteCourse(course);
      _statusMessage = null;
      _errorMessage = null;
      _isMutating = false;
      _setListState();
      return true;
    } on Exception catch (e) {
      _courses = previousCourses;
      _statusMessage = null;
      _errorMessage = e.toString();
      _isMutating = false;
      _setState(CourseState.error);
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_state == CourseState.error) {
      _state = _courses.isEmpty ? CourseState.empty : CourseState.success;
    }
    notifyListeners();
  }

  void _setListState() {
    _state = _courses.isEmpty ? CourseState.empty : CourseState.success;
    notifyListeners();
  }

  void _setState(CourseState s) {
    _state = s;
    notifyListeners();
  }
}
