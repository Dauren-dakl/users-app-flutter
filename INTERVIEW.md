# Interview Questions & Stories

## Level 3: 20 Questions (3 sentences each)

1. **StatelessWidget vs StatefulWidget**
   StatelessWidget is immutable and doesn't store state. StatefulWidget has mutable state via its State object. In my app, `UsersScreen` is Stateless, and `ProfileScreen` is Stateful (for the photo).

2. **watch, read, select in Provider**
   `watch` subscribes to changes and rebuilds the widget. `read` reads the value without subscribing. `select` rebuilds only when a specific part changes. I use `watch` in `UsersScreen` and `read` in `onPressed`.

3. **ChangeNotifier**
   ChangeNotifier is a class that holds state and calls `notifyListeners()` when it changes. `UsersModel` and `SettingsModel` extend it. It separates UI from business logic.

4. **Future and async/await**
   Future represents a result of an asynchronous operation. async/await is syntactic sugar to write asynchronous code like synchronous. I use `await _repo.getAll()` in `UsersModel.load()`.

5. **sealed class**
   A sealed class restricts its subclasses (the compiler knows all of them). I use `ApiException` as sealed to make the `switch` exhaustive. Without `default`, the compiler forces me to handle every case.

6. **Network error handling**
   I catch errors in `ApiClient` and convert them to `ApiException` (NoConnection, Server, NotFound). In `UserRepository`, I catch `NoConnection` and return cache. The model catches `ApiException` and passes it to the UI.

7. **fromJson and toJson**
   `fromJson` is a factory method that creates an object from a Map (JSON). `toJson` converts an object to a Map for sending to the server. `User` has both.

8. **int vs double in JSON**
   JSON doesn't distinguish int and double; it's just a number. In Dart, types are strict, so if the server sends 1 instead of 1.0, it can cause a cast error. I use `double.parse` in `Geo` for `lat` and `lng`.

9. **SharedPreferences**
   SharedPreferences is a simple key-value storage for settings. I store `darkMode` and `cityFilter`. It works on all platforms.

10. **flutter_secure_storage vs SharedPreferences**
    SharedPreferences stores data in plain text (XML/plist). flutter_secure_storage uses Keychain on iOS and Keystore on Android. I use it for the auth token.

11. **path_provider**
    path_provider helps find correct directory paths (Documents, Temporary). I use `getApplicationDocumentsDirectory()` for `users.json` cache. This prevents the OS from deleting the data.

12. **Navigator.push**
    Navigator.push opens a new screen on top of the current one. `MaterialPageRoute` provides the standard animation. I use it to go to `UserDetailScreen`.

13. **RefreshIndicator**
    RefreshIndicator is a widget that allows pull-to-refresh. I use it in `UserList`. It calls `m.load()` on swipe.

14. **MockClient**
    MockClient is a fake HTTP client from `package:http/testing`. I use it in `user_repository_test.dart` to test 404, 500, and SocketException. It doesn't make real requests.

15. **unit test vs widget test**
    Unit test checks logic (e.g., `User.fromJson`). Widget test checks UI (e.g., that the Retry button appears). I have both.

16. **abstract interface class**
    It defines a contract (methods) without implementation. I use `UserRepository` as an interface, and `HttpUserRepository` and `FakeUserRepository` as implementations. This allows swapping in tests.

17. **key.properties and .jks in Git**
    They contain passwords and signing keys. If committed, anyone can sign an APK as me. I added them to `.gitignore`. They are not in Git history.

18. **--dart-define**
    A flag that passes compile-time constants to the app. I use it for `API_HOST` and `USE_FAKES`. It doesn't work at runtime.

19. **--obfuscate and --split-debug-info**
    `--obfuscate` mangles class and method names to hinder reverse engineering. `--split-debug-info` extracts debug info to a separate folder to read stack traces. I used them for the release APK.

20. **applicationId**
    It's a unique identifier (like `kz.dauren.users`). It is used for installation and updates in Google Play. If changed after publishing, the store treats it as a new app.

---

## Level 5: Three Stories

### Story 1: Bug story (5 beats)
- **Symptom:** The release APK on a real phone showed an empty user list.
- **Wrong guess:** I thought the API was down and checked the server.
- **What found it:** I opened DevTools → Network and saw the request never went out. I forgot to add `INTERNET` permission in `AndroidManifest.xml`. Debug builds add it automatically; release builds do not.
- **The fix:** Added `<uses-permission android:name="android.permission.INTERNET"/>`.
- **Habit:** Now I always check the manifest for permissions before a release.

### Story 2: Design decision
- **Why provider and not setState?** I chose provider because two screens need to update when data changes. With setState, I would have to pass callbacks through constructors. Provider allows this via `context.watch`.

### Story 3: What I would do differently
- **What:** I would start by writing `FakeUserRepository` and build all screens against it. The real API came late, and we built the UI around its quirks. With a fake first, we would have found bugs faster and written tests sooner.