# Practice 12 Notes

## Level 1: Package Verdicts
- **shared_preferences**: Verified publisher flutter.dev, released recently, all platforms, MIT, depends on path_provider.
- **flutter_secure_storage**: Publisher not verified, released recently, iOS/Android/Mac/Web, MIT, depends on platform channels.
- **path_provider**: Verified publisher flutter.dev, all platforms, MIT.
- **image_picker**: Verified publisher flutter.dev, all platforms, MIT.
- **permission_handler**: Publisher Baseflow, Android/iOS/Web, MIT.
- **url_launcher**: Verified publisher flutter.dev, all platforms, BSD-3-Clause.

**Caret (^1.2.0)**: accepts >=1.2.0 <2.0.0. Refuses 2.0.0 and higher. `pubspec.lock` pins exact versions, so app builds are reproducible.

## Level 3: Security
- `prefs.setString('token', ...)` writes to a plain XML/plist in the app folder. Readable via backup, root, or a USB cable.
- **iOS Keychain**: May persist after app uninstall (can be accessed by other apps or if reinstall the same bundle ID). To clear, need to delete the key manually.
- **Android Lock Screen**: If the lock screen is removed, the encryption keys are no longer protected by the user's lock. Keystore may invalidate the stored token.

## Level 5: Permissions
- **Android**: 2 "Deny" -> 3rd tap -> permanentlyDenied -> own dialog -> openAppSettings().
- **iOS**: 2 "Don't Allow" -> 3rd tap -> permanentlyDenied -> own dialog. The fourth state is "Limited" (iOS 14+).