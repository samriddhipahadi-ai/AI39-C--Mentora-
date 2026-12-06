# mentora

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Student Profile and Photo Upload (Kritima)

- Students can view and edit their profile.
- Students can update their personal information.
- Students can upload a profile photo from the gallery.
- Supported photo formats: JPG and PNG.
- Maximum photo size: 5 MB.
- Student profile form validation is covered by tests.

## Sprint 2: Role-based dashboard navigation

- After login the app reads the user's role and opens `DashboardShell`.
- Students get Home, Discover, My Classes, Messages and Profile tabs.
- Teachers get Home, Classes, Create, Messages and Profile tabs.
- Profile data is kept in `ProfileStore` until the backend is ready.

Run the checks with `flutter analyze` and `flutter test`.



## Sprint 3: Firebase, search and filters

- Sign-up, sign-in and password reset use Firebase Authentication.
- Every person's profile is saved in the Firestore collection `users`.
- Teachers are also published in `teachers`, which Discover, search and the filters read.
- `TeacherRepository` and `UserRepository` are the only places that talk to Firestore. Tests replace them with in-memory versions, so tests never need Firebase.
- The subject and level filter is `TeacherFilterBar`, and the filtering itself is `TeacherSearch.apply`.
- Security rules are in `firestore.rules`: each person can only change their own data.

Run the checks with `flutter analyze` and `flutter test`.
## Student Home Dashboard

- Displays the student's learning summary and teacher count.
- Shows the student's academic level and subjects.
- Includes a shortcut to the student profile.
- Handles teacher loading and error states.
- Supports refreshing teacher data.
- Recommendation and teacher filter behavior are covered by tests.

Run lutter analyze and lutter test to verify the project.

## Student Home Dashboard

- Displays the student's learning summary and teacher count.
- Shows the student's academic level and subjects.
- Includes a shortcut to the student profile.
- Handles teacher loading and error states.
- Supports refreshing teacher data.
- Recommendation and teacher filter behavior are covered by tests.

Run lutter analyze and lutter test to verify the project.
