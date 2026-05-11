class Subject {
  final String id;
  final String name;
  final String description;
  final String schedule;
  final String time;
  final String bannerColor;

  const Subject({
    required this.id,
    required this.name,
    required this.description,
    required this.schedule,
    required this.time,
    required this.bannerColor,
  });

  static List<Subject> get defaultSubjects => const [
        Subject(
          id: '1',
          name: 'Mobile App Development',
          description:
              'This course covers the fundamentals of building cross-platform mobile applications using Flutter and Dart. Students will learn UI design, state management, API integration, and deployment strategies for Android and iOS platforms.',
          schedule: 'Monday & Wednesday',
          time: '10:00 AM – 12:00 PM',
          bannerColor: '4CAF50',
        ),
        Subject(
          id: '2',
          name: 'Software Re-engineering',
          description:
              'An in-depth study of software maintenance, reverse engineering, and system modernization techniques. Topics include code refactoring, legacy system migration, design pattern application, and quality assessment methodologies.',
          schedule: 'Tuesday & Thursday',
          time: '1:00 PM – 3:00 PM',
          bannerColor: '2196F3',
        ),
        Subject(
          id: '3',
          name: 'Management Information Systems (MIS)',
          description:
              'Explores how organizations use information systems to achieve business objectives. Covers database management, enterprise systems, decision-support tools, and the strategic role of IT in modern businesses.',
          schedule: 'Friday',
          time: '9:00 AM – 12:00 PM',
          bannerColor: '9C27B0',
        ),
      ];
}
