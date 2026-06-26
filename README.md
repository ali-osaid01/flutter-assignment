NAME: Ali Osaid
ROLL NO: SE221025

# Student Course Management App

A Flutter application featuring user authentication, full CRUD course management via the JSONPlaceholder REST API, offline course caching, Provider state management, and a repository-based architecture.

## Branch

`feature/offline-cache-and-state-manangement`

## Features

- User registration with form validation and password strength indicator
- Login with "Remember Me" persistent session
- Dashboard with profile card and subject overview
- Course list: fetch all courses from API with loading and error states
- Add course: create a new course via POST request
- Edit course: update an existing course via PUT request (form pre-filled)
- Delete course: remove a course with confirmation dialog via DELETE request
- Offline course list support using locally cached data
- Pull-to-refresh for course synchronization
- Search/filter by title, description, course ID, or user ID
- Optimistic update and delete actions with rollback on API failure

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

Course data follows this flow:

```
UI Screens -> CourseController (Provider) -> CourseRepository -> CourseService -> JSONPlaceholder API
                                                    |
                                                    v
                                           CourseLocalDatabase
                                           SharedPreferences cache
```

Responsibilities:

- **UI screens:** render loading, success, empty, cached, and error states.
- **CourseController:** owns Provider state, search query, loading flags, optimistic updates, and rollback behavior.
- **CourseRepository:** decides whether to use remote API data or cached local data, and keeps the cache updated after successful API calls.
- **CourseService:** handles HTTP requests only.
- **CourseLocalDatabase:** persists fetched course JSON in `SharedPreferences` for offline reads.

```
lib/
├── controllers/     # ChangeNotifier state management
├── database/        # Local persistent course cache
├── enums/           # Auth/course/gender state enums
├── models/          # Data classes with JSON serialization
├── repositories/    # CourseRepository data coordination
├── screens/         # UI screens
├── services/        # HTTP API services only
├── validators/      # Form validation logic
└── widgets/         # Reusable widgets
```

## Offline and State Management Approach

The app uses `Provider` with `ChangeNotifier` controllers. `CourseController` exposes loading, success, error, empty, cached-data, and search states to the UI without requiring course screens to call `setState` for API results.

After a successful course fetch, `CourseRepository` stores the course list in `SharedPreferences` through `CourseLocalDatabase`. On the next load, if the API request fails and cached courses exist, the repository returns cached data with a message so the UI can continue working offline. When internet access is available again, pull-to-refresh calls the API and refreshes the local cache.

Delete and update actions are optimistic: the UI changes immediately, the repository performs the API request, and the controller restores the previous list if the API request fails.

Because JSONPlaceholder simulates writes without persisting them, the local database also tracks locally edited and deleted remote course IDs. This prevents a later refresh from reintroducing a course that the app already updated or deleted successfully.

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
| shared_preferences  | ^2.3.2   | Offline course cache and auth/session storage |
| http                | ^1.2.2   | REST API HTTP client       |
| cupertino_icons     | ^1.0.8   | iOS-style icons            |

## Screenshots

| Dashboard | Course List |
|-----------|-------------|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Course List](docs/screenshots/course-list.png) |

| Add Course | Edit Course |
|------------|-------------|
| ![Add Course](docs/screenshots/add-course.png) | ![Edit Course](docs/screenshots/edit-course.png) |

| Offline Cache |
|---------------|
| ![Offline Cache](docs/screenshots/offline-cache.png) |
