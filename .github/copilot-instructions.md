## Purpose

This document provides focused, actionable guidance for AI coding agents working on this Flutter app ("Kristos Global"). Include only code-and-repo-discoverable facts and small examples that accelerate edits.

## Big picture (what matters)
- Single Flutter app (mobile + desktop folders present). Entry point: `lib/main.dart` which initializes Firebase and launches `HomePage`.
- UI pattern: pages are wrapped by `MainScaffold` (see `lib/main.dart`) which provides a common `Drawer` navigation. New pages are generally passed as the `child` parameter to `MainScaffold`.
- Modular screens: look for module files in `lib/` (examples: `dashboard.dart`, `login.dart`, `classroom_module.dart`, `lesson_content_module.dart`). Many modules expect simple constructor params (e.g., `ClassroomModule(studentId: String)`).
- Backend: Firebase is used for Auth, Firestore and Storage. Options are in `lib/firebase_options.dart` and currently return the Android set of options (see note below).

## Key files / directories to reference
- `lib/main.dart` — app entry, Firebase init: `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` and `MainScaffold`/navigation patterns.
- `lib/firebase_options.dart` — hard-coded FirebaseOptions; currently returns `android` only.
- `android/app/google-services.json` — Android Firebase config is present.
- `pubspec.yaml` — deps list (firebase_core, firebase_auth, cloud_firestore, firebase_storage, file_picker, image_picker).
- `test/widget_test.dart` — existing test harness (run with `flutter test`).
- `analysis_options.yaml` — lint rules used by the project.

## Important, project-specific notes (do not change lightly)
- Firebase: `DefaultFirebaseOptions.currentPlatform` returns `android`. iOS, macOS, web, and windows are not configured here; avoid assuming platform-agnostic firebase behavior.
- `lib/firebase_options.dart` contains API key-like strings — treat these as repo-tracked config (do not attempt to rotate without owner instruction). If reconfiguring Firebase, prefer using `flutterfire` CLI to regenerate options and ensure `google-services.json`/`GoogleService-Info.plist` are placed in platform folders.
- Navigation: the drawer uses `Navigator.pushReplacement(...)` extensively; follow the same pattern if replacing the top screen. For modal flows (e.g., Classroom -> enter Student ID) the source shows an input dialog then `Navigator.pushReplacement` with `MainScaffold(child: ClassroomModule(studentId: ...))`.
- UI styling: the app uses a limited color scheme (deepOrange / orange variants) and `MainScaffold` sets app-level scaffolding. Respect these styles when adding pages.

## Build / run / test (developer flows)
- Install deps: `flutter pub get`.
- Run in debug (preferred when making UI changes): `flutter run -d <device>` (e.g., `flutter run -d windows` or `flutter run -d emulator-5554`).
- Build Android APK: either `flutter build apk` or from the `android/` dir use Gradle: on Windows `cd android; .\gradlew.bat assembleRelease`.
- Run tests: `flutter test` (uses `test/widget_test.dart`).

## Common patterns and examples
- Main entry / Firebase init (from `lib/main.dart`):

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

- Wrap new pages using `MainScaffold(child: YourPage())` so the drawer and app chrome remain consistent.
- Classroom flow example (drawer): shows a prompt for a Student ID; the app expects a non-empty string for `ClassroomModule(studentId: ...)`.

## Integration points and libraries to be aware of
- Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` (data/identity/storage). Follow the existing usage patterns in `lib/` files.
- File/Media pickers: `file_picker`, `image_picker` are in `pubspec.yaml` and used in `main.dart` imports — prefer their APIs for file selection and camera/gallery access.

## What an AI agent should do first when editing
1. Open `lib/main.dart` to understand the page wrapper (`MainScaffold`) and drawer-based flows.
2. Search `lib/` for the module to change (e.g., `classroom_module.dart`) to find expected constructor params and data shapes.
3. If Firebase changes are required, flag that `lib/firebase_options.dart` is android-only and request owner confirmation before modifying credentials or regenerating options.

## Where to leave TODOs and PR notes
- Add implementation comments in the local feature file under `lib/` and create a short PR note referencing `lib/main.dart` and `lib/firebase_options.dart` if changes affect initialization or platform configuration.

If any item above is unclear or you'd like me to expand on examples (navigation examples, API call locations, or a short checklist for PRs), tell me which area to elaborate.
