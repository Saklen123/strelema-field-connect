Strelema Field Connect
An offline-first Flutter application for constituency statistics, citizen grievance collection and synchronization. Developed for the Strelema Stage 2 Flutter Developer Assessment.
Project overview
Field workers need to collect grievances in areas with inconsistent network connectivity. This application is designed to save those submissions immediately on the device, track their synchronization status and let users retry synchronization when a connection becomes available.

The dashboard uses bundled mock JSON data. The synchronization endpoint is simulated through Dio; no live backend, API credentials or database server are required.
Features
- Multi-client dashboard for all seven client profiles specified in the assessment.
- Constituency statistics, voter outreach, grievance KPIs, sentiment charts and ward-level filtering.
- Validated grievance form with citizen name, 10-digit mobile number, client, ward, category, sentiment, notes and optional photo.
- Offline persistence using SQLite, including unique grievance identifiers and durable local photo paths.
- Connectivity monitoring and a sync queue with pending/synced statuses, manual synchronization, loading and error handling, and retry support.
- Mock synchronization acknowledgement and duplicate prevention using stable grievance identifiers.
- Shared Material UI theme, responsive layout components and Inter typography.
Technology stack
Technology	Purpose
Flutter / Dart	Mobile application development
flutter_bloc	Event-driven state management
GetIt	Dependency injection
sqflite	On-device SQLite persistence
Dio	Mock REST synchronization
connectivity_plus	Connectivity monitoring
image_picker / path_provider	Photo selection and local storage
uuid	Unique grievance record identifiers
fl_chart	Dashboard charts
google_fonts	Inter typography
flutter_test, bloc_test, mocktail	Automated testing
Architecture
The project follows a feature-first Clean Architecture structure.
lib/
├── app.dart
├── main.dart
├── core/
│   ├── bloc/
│   ├── constants/
│   ├── database/
│   ├── di/
│   ├── errors/
│   ├── network/
│   ├── services/
│   ├── theme/
│   └── widgets/
├── features/
│   ├── dashboard/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── grievance/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── connectivity/
│   │   └── bloc/
│   ├── sync/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── splash/
└── navigation/

assets/
├── mock/
├── images/
└── fonts/

test/
integration_test/
The presentation layer sends events to BLoCs and renders their states. Use cases coordinate business logic, repositories abstract data access, and data sources manage JSON assets, SQLite and mock synchronization. Dependencies are registered through GetIt.
Data flow
```mermaid
flowchart TD
    UI[Flutter screens] --> BLoC[Feature BLoCs]
    BLoC --> UC[Use cases]
    UC --> Repo[Repositories]
    Repo --> JSON[Bundled mock JSON]
    Repo --> DB[(SQLite)]
    Repo --> Dio[Dio mock interceptor]
    Dio --> Receipt[Local mock acknowledgement]
    Receipt --> Repo
```
Offline and synchronization design
1. Validate the grievance input and generate a stable unique identifier.
2. Copy any selected photo into application-specific storage.
3. Persist the grievance and optional photo path in SQLite with pending status.
4. Allow the user to view the queued record even without connectivity, including after an application restart.
5. When the user initiates synchronization, check connectivity and submit pending entries through the Dio mock implementation.
6. Mark a record as synced only after a successful acknowledgement. Failed records remain pending and may be retried.
7. Use the existing grievance identifier to support idempotent mock acknowledgements and avoid duplicate processing.
The local mock receipt mechanism demonstrates synchronization semantics; it does not transmit or back up citizen information to a remote server.
Getting started
Prerequisites
- Flutter SDK and Dart SDK compatible with the constraints in pubspec.yaml.
- Android SDK and an Android emulator or physical device.
- Git.
- Bundled mock JSON assets, application logo and any required Inter font assets included in the repository.
For iOS development, use a Mac with the required Xcode tooling. The assessment deliverable is an Android APK.
Installation
Clone this public repository, open its root directory and run:
flutter doctor
flutter pub get
flutter devices
flutter run
No backend configuration, API token, server installation or database deployment is necessary. SQLite creates the local application database on first use.

If runtime font fetching is disabled, keep all required Inter font weights in the bundled assets so that the application can also start offline. Include the font license with the assets.
Testing and verification
Run from the project root:
flutter analyze
flutter test
flutter test --coverage
Run the offline synchronization integration test on an Android device or emulator:
flutter test integration_test/offline_sync_test.dart -d DEVICE_ID
Replace DEVICE_ID with a value returned by flutter devices.

Key scenarios to verify:
- Switching clients updates the dashboard and its ward data.
- Invalid citizen details cannot be submitted.
- A valid grievance can be saved while airplane mode is on.
- The record and photo remain available after restarting the application.
- Synchronization cannot complete without connectivity.
- Pending grievances can be synchronized after reconnecting.
- A failed synchronization can be retried without creating a duplicate grievance.
- No pending items remain after all records receive successful mock acknowledgements.
Optional mock failure scenario
If the fail-first-attempt simulation is enabled in the project, run the following to exercise the retry flow:
flutter run --dart-define=MOCK_FAIL_FIRST_ATTEMPT=true
Use a normal run or build without this flag for the standard submission demonstration.
Android APK
Build a debug APK accepted by the assessment:
flutter build apk --debug
The generated file is available at:
build/app/outputs/flutter-apk/app-debug.apk
Install the APK on an Android device to verify the actual deliverable before submission.
Demo and assessment scope
The demonstration should show client switching, constituency metrics and ward reports, offline grievance entry, persistent pending synchronization status and successful mock synchronization after connectivity returns.

Client names and constituency labels follow the supplied assessment brief. Mock statistics, ward metrics and grievance examples are fictional and are not verified political data. Use only fictional citizen details and non-sensitive sample photos during testing.

This is an assessment prototype. The SQLite database is local, the backend is mocked, and remote backup, authentication and production-grade data security are outside its current scope.