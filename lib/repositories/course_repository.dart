import '../database/course_local_database.dart';
import '../models/course.dart';
import '../services/course_service.dart';

class CourseRepositoryResult {
  final List<Course> courses;
  final bool isFromCache;
  final String? message;

  const CourseRepositoryResult({
    required this.courses,
    required this.isFromCache,
    this.message,
  });
}

class CourseRepository {
  final CourseService _apiService;
  final CourseLocalDatabase _localDatabase;

  CourseRepository({
    CourseService? apiService,
    CourseLocalDatabase? localDatabase,
  }) : _apiService = apiService ?? CourseService(),
       _localDatabase = localDatabase ?? CourseLocalDatabase();

  Future<CourseRepositoryResult> getCourses() async {
    final cachedCourses = await _localDatabase.getCourses();
    final deletedCourseIds = await _localDatabase.getDeletedCourseIds();
    final editedCourseIds = await _localDatabase.getEditedCourseIds();

    try {
      final remoteCourses = await _apiService.fetchCourses();
      final localOnlyCourses = cachedCourses.where((course) => course.id > 100);
      final editedCourses = {
        for (final course in cachedCourses)
          if (editedCourseIds.contains(course.id)) course.id: course,
      };
      final syncedRemoteCourses = remoteCourses
          .where((course) => !deletedCourseIds.contains(course.id))
          .map((course) => editedCourses[course.id] ?? course);
      final courses = [...localOnlyCourses, ...syncedRemoteCourses];
      await _localDatabase.saveCourses(courses);

      return CourseRepositoryResult(courses: courses, isFromCache: false);
    } on Exception catch (e) {
      if (cachedCourses.isNotEmpty) {
        return CourseRepositoryResult(
          courses: cachedCourses,
          isFromCache: true,
          message: 'Showing saved courses. Connect to the internet to refresh.',
        );
      }

      throw CourseServiceException('No cached courses available. $e');
    }
  }

  Future<Course> createCourse({
    required String title,
    required String body,
  }) async {
    final created = await _apiService.createCourse(title: title, body: body);
    final cachedCourses = await _localDatabase.getCourses();
    final nextId = _nextLocalId(cachedCourses);
    final localCourse = created.copyWith(id: nextId);

    await _localDatabase.upsertCourse(localCourse);
    return localCourse;
  }

  Future<Course> updateCourse(Course course) async {
    final savedCourse = course.id > 100
        ? course
        : await _apiService.updateCourse(course);
    await _localDatabase.upsertCourse(savedCourse, trackEdit: course.id <= 100);
    return savedCourse;
  }

  Future<void> deleteCourse(Course course) async {
    if (course.id <= 100) {
      await _apiService.deleteCourse(course.id);
    }

    await _localDatabase.deleteCourse(
      course.id,
      trackDeletion: course.id <= 100,
    );
  }

  int _nextLocalId(List<Course> courses) {
    if (courses.isEmpty) return 101;

    final maxId = courses
        .map((course) => course.id)
        .reduce((current, next) => current > next ? current : next);
    return maxId + 1;
  }
}
