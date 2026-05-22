NAME: Ali Osaid
ROLL NO: SE221025

# Student Course Management App

A Flutter application featuring user authentication and full CRUD course management via the JSONPlaceholder REST API.

## Branch

`feature/course-api-integration`

## Features

- User registration with form validation and password strength indicator
- Login with "Remember Me" persistent session
- Dashboard with profile card and subject overview
- Course list: fetch all courses from API with loading and error states
- Add course: create a new course via POST request
- Edit course: update an existing course via PUT request (form pre-filled)
- Delete course: remove a course with confirmation dialog via DELETE request

## API Integration

**Base URL:** `https://jsonplaceholder.typicode.com`

**Endpoint:** `/posts`

**Documentation:** https://jsonplaceholder.typicode.com/guide

| Operation | Method | Endpoint        |
|-----------|--------|-----------------|
| Read      | GET    | /posts          |
| Create    | POST   | /posts          |
| Update    | PUT    | /posts/:id      |
| Delete    | DELETE | /posts/:id      |

**Field mapping:**

| JSONPlaceholder field | App usage   |
|-----------------------|-------------|
| `id`                  | Course ID   |
| `title`               | Course title|
| `body`                | Description |
| `userId`              | Instructor  |

> Note: JSONPlaceholder is a fake API used for testing. POST/PUT/DELETE requests are simulated — responses are valid but data is not actually persisted on the server.

## Architecture

```
lib/
├── controllers/    # ChangeNotifier state management (AuthController, CourseController)
├── models/         # Data classes with JSON serialization (User, Subject, Course)
├── services/       # HTTP API layer using the http package (CourseService)
├── screens/        # UI screens (Login, Register, Dashboard, CourseList, Add, Edit)
├── widgets/        # Reusable widgets (CustomTextField)
├── validators/     # Form validation logic (AppValidator)
└── enums/          # State enums (AuthState, CourseState, Gender)
```

## Setup

```bash
flutter pub get
flutter run
```

## Dependencies

| Package             | Version  | Purpose                    |
|---------------------|----------|----------------------------|
| flutter             | SDK      | UI framework               |
| provider            | ^6.1.2   | State management           |
| shared_preferences  | ^2.3.2   | Persistent local storage   |
| http                | ^1.2.2   | REST API HTTP client       |
| cupertino_icons     | ^1.0.8   | iOS-style icons            |

## Screenshots

> Add screenshots here after running the app.
