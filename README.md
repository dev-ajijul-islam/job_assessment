# Notice 101

A single-screen Flutter notice board app built for the **Notice 101** assessment assignment.

## Tech Stack & Architecture

- **Flutter**: 3.50.0 / Dart 3.14.0+
- **State Management**: `flutter_riverpod` (with `riverpod_annotation` codegen)
- **Navigation**: `go_router`
- **Networking & Mocking**: `dio` with a custom `MockNoticesInterceptor`
- **Data Models**: `freezed` & `json_annotation`
- **Localization**: `easy_localization` (English & Bangla)
- **Storage**: `shared_preferences`

### Architecture Choice

I followed a **Feature-first Clean Architecture** pattern structured under `lib/features/notices/`:

- `domain/`: Contains `Notice`, `NoticeCategory`, `NoticesRepository` interface, and domain exceptions.
- `data/`: Contains `NoticesRepositoryImpl`, `NoticeDto`, `MockNoticesInterceptor`, and `SharedPreferences` persistence.
- `presentation/`: Contains `NoticesScreen`, Riverpod controllers, and UI widgets.

The presentation layer strictly imports only from `domain` and `core`. No screen or controller imports classes from `data`.

---

## App Screenshots

| Skeleton Loading | Bangla (Light Theme) | English (Light Theme) | In-Place Card Expansion |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/01_skeleton_loading.png" width="200"> | <img src="assets/screenshots/03_light_bn_main.png" width="200"> | <img src="assets/screenshots/02_light_en_main.png" width="200"> | <img src="assets/screenshots/04_notice_expanded.png" width="200"> |

| Unread Filter | Dark Theme | Empty State | Save Failure Rollback |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/05_unread_filter.png" width="200"> | <img src="assets/screenshots/06_dark_mode.png" width="200"> | <img src="assets/screenshots/08_empty_state.png" width="200"> | <img src="assets/screenshots/09_mark_failed.png" width="200"> |

---

## Demo Video & Screen Recording

A 30-second screen recording demonstrating skeleton loading, bilingual toggling, filter chips, optimistic mark-as-read, swipe gestures, and dark mode is embedded below:

<video src="assets/screenshots/Screen_recording_20261209_132532.mp4" controls width="100%" style="max-width: 600px;"></video>

*(Direct link: [Notice 101 Screen Recording](assets/screenshots/Screen_recording_20261209_132532.mp4))*

---

## Key Technical Decisions

1. **5-Second Delayed Mock API**:
   - `MockNoticesInterceptor` intercepts `GET /notices` and introduces a 5-second delay before returning data from `assets/mock/notices.json`. This ensures the animated skeleton loading state is easily verifiable during evaluation.

2. **Optimistic Updates with Soft Rollback**:
   - Tapping an unread notice immediately expands the card and marks it read in local state, instantly updating the unread badge count.
   - If the mock POST request fails, the notice rolls back to unread, and a SnackBar pops up with a **RETRY** action. No raw exception strings are shown to the user.
   - Guarded against double-taps using `inFlightIds` and `isMarkingAll` flags.

3. **Persistent Read State**:
   - Read states are stored in memory inside the mock interceptor during the session and written to `SharedPreferences` so read statuses survive app restarts.

4. **Accessibility & Design Palette**:
   - Unread items use typography (bold title), a "NEW" badge, and a dot indicator alongside colors so they stand out without depending on color alone.
   - Followed the brief's palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) with full Light and Dark mode support.

---

## How to Run

1. Ensure Flutter is set up on your machine (`flutter doctor`).
2. Fetch packages and run code generation:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app:
   ```bash
   flutter run
   ```
4. Run tests and static analysis:
   ```bash
   flutter test
   flutter analyze
   ```

---

## What Was Cut & Trade-offs

- **URL Launcher**: Tapping an attachment chip triggers a confirmation SnackBar showing the link name instead of opening an external browser, avoiding extra external dependencies.
- **Backend Infrastructure**: Replaced with the Dio mock interceptor as instructed in the brief.

---

## What I Would Add With More Time

- Golden UI tests and complete integration tests covering optimism rollbacks and swipe gestures.
- Dynamic relative timestamps (e.g., `2 hours ago`, `Yesterday`) localized in English and Bangla.
- Search bar and scroll position restoration across filter changes.

---

## AI Usage Log

Per the assignment guidelines, here is how I used AI tools during development, including the specific prompts and how I verified the generated output:

1. **Initial Project Setup & Domain Layer**
   - **Prompt:** *"Help me structure a single-feature Flutter project `lib/features/notices/` using Clean Architecture with domain, data, and presentation folders. Create a Freezed Notice model and abstract NoticesRepository interface."*
   - **My Action:** Reviewed the generated model files, updated category mapping to type-safe enums (`exams`, `classes`, `general`), and ensured domain classes had no dependencies on data packages.

2. **Dio Mock Interceptor & Local Storage**
   - **Prompt:** *"Write a Dio interceptor that loads notices.json from assets with a 5-second delay for GET requests, and handles POST requests for mark-as-read while persisting state to SharedPreferences."*
   - **My Action:** Tested the 5-second delay to ensure skeleton loading rendered smoothly and confirmed read status persisted across app cold starts.

3. **Riverpod Controller & Optimistic Rollback**
   - **Prompt:** *"Create a Riverpod Notifier for notices that updates local state optimistically on tap, debounces double-taps, and reverts state if the network call fails."*
   - **My Action:** Added `inFlightIds` tracking to prevent race conditions and wired up a custom UI event stream for localized retry SnackBars.

4. **UI Components, Themes & Localization**
   - **Prompt:** *"Create a NoticesScreen using Material 3 and easy_localization (EN/BN) with in-place card expand, unread indicators, category filter chips, and light/dark theme support."*
   - **My Action:** Replaced any hardcoded strings with translation keys, configured `GlobalMaterialLocalizations` delegates for Bengali, and verified color contrast in dark mode.
