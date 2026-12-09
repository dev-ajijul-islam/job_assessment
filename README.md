# Notice 101

A single-screen Flutter notice board built for the **Notice 101** assessment.

## How to Run

1. Ensure Flutter (`3.50.0` / Dart `3.14.0`+) is installed and on your `PATH`.
2. Install dependencies and generate code:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app:
   ```bash
   flutter run
   ```
4. Verify static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```

## Key Decisions

- **Feature-first Clean Architecture (`features/notices/{data,domain,presentation}`)**:
  - `domain` defines `Notice`, `NoticeCategory`, `NoticesRepository`, and domain exceptions (`NoticesLoadException`, `NoticeSaveException`).
  - `data` implements `NoticesRepositoryImpl`, `NoticeDto`, and `MockNoticesInterceptor` (Dio interceptor).
  - `presentation` imports only `domain` and `core` — screens and controllers never import `data`.
- **Dio Mock Interceptor + Local Persistence**:
  - `MockNoticesInterceptor` serves 12 bilingual notices from `assets/mock/notices.json` after a 5-second delay on `GET /notices` (so the skeleton loading state is clearly visible), keeps read flags in memory, and persists overrides to `SharedPreferences` across app restarts.
- **Optimistic Updates & Kind Rollback**:
  - Tapping an unread notice expands it in place and immediately marks it read (decrementing the unread badge). Double-tap protection (`inFlightIds` / `isMarkingAll`) prevents duplicate requests.
  - If `POST /notices/{id}/read` or `POST /notices/read-all` fails, the state rolls back cleanly and shows a snackbar (`Couldn't mark as read`) with a `RETRY` action — no raw errors are ever shown.
- **Deterministic Failure Simulation**:
  - A tune icon in the app bar opens **Simulation Controls** with one-shot switches (`Fail next load once`, `Fail next save once`, `Reset all to initial state`) so reviewers can verify the Error state and Save-failed rollback deterministically without random failures.
- **Localization & Theme**:
  - `easy_localization` powers English (`en`) and Bangla (`bn`) with zero hard-coded user text.
  - Light and Dark themes use the suggested palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) via `ThemeExtension<NoticeThemeExtension>` and `AppSpacing`.

## What Was Cut

- **Real URL launching (`url_launcher`)**: Attachment chips display a localized confirmation snackbar instead of opening an external browser, keeping dependencies minimal and offline-safe.
- **Real backend / push notifications**: Replaced by the Dio mock interceptor per the brief.

## What I Would Do With More Time

- Add golden tests and full widget/integration tests covering loading, empty, error, optimistic rollback, and swipe-to-undo flows.
- Add `url_launcher` for attachment links and relative time formatting (`2 h ago`, `Yesterday`) localized in EN/BN.
- Add search and persistent filter/scroll restoration.

## AI Usage Log

Prompts used during development (one by one):
1. `"check previous conversation"` — Reviewed the 10MS Junior Product Engineer (Flutter) job circular and Notice 101 assignment brief PDF.
2. `"do here /Users/ajijulislam/VisualStudioProjects/job_assessment/job_assessment"` — Set up dependencies, bilingual mock JSON (12 notices), EN/BN translations, Light/Dark theme, GoRouter, Dio mock interceptor with SharedPreferences persistence, Riverpod controller with optimistic updates & rollback, single-screen UI with in-place expand, skeleton/empty/error states, category chips, swipe-to-toggle with undo, attachment chips, and simulation controls.
3. `"no need extra test or an other builds just finish the task as well error free , dont take long time"` — Focused on finishing codegen, `flutter analyze`, `dart format`, and git commits cleanly.
