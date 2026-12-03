# StyleTS

StyleTS is the CSS3344 Lab 04 outfit wardrobe. Create an account on the device, pick one of seven aesthetics, and keep outfit photos, titles, and notes in a local wardrobe. The selected aesthetic sets the accent. The wardrobe header switches between light and dark themes.

## Requirements

- Flutter 3.47.8 or later and Dart 3.13.7 or later, below 4.0.
- Android Studio with the Flutter and Dart plugins, JDK 17 or later, and the Android SDK. The target device needs Android 7.0 (API 24) or later. The emulator needs an enabled camera.
- Windows desktop development requires Visual Studio with the **Desktop development with C++** workload. The Windows runner uses SQLite FFI. Media capture uses Android.

## Run

Open this directory in Android Studio using **File → Open**. Select an Android device, then run `lib/main.dart`. To use an emulator, create a Pixel 7 with API 34 and enable a virtual camera in Device Manager.

```sh
flutter pub get
flutter devices
flutter run -d emulator-5554
```

Use the device ID shown by `flutter devices`. On Windows, `flutter run -d windows` starts the Windows runner.

## Data and media

- **Authentication.** Email addresses are trimmed, normalized to lowercase, and unique. Passwords use a random salt and the lab's 10,000 rounds of SHA-256.
- **SQLite.** `styles.db` keeps users and outfits. A foreign key links outfits to their owner and deletes dependent outfits when a user is removed. The `(user_id, category)` index supports wardrobe filtering. Photos are stored as raw JPEG BLOBs. The wardrobe only queries the selected aesthetic for the signed-in user.
- **Camera.** The Android camera opens with a live preview, prefers the back camera, supports switching lenses, and returns the captured JPEG bytes to the New fit sheet. Audio capture is disabled. The controller is released when the screen or app becomes inactive and reopens when needed.
- **Navigation.** Android Back returns from My Wardrobe to the aesthetic picker. The viewer supports pinch-to-zoom and asks before deleting an outfit.
- **Theme.** `ThemePrefs` saves `dark` or `light` under `app_theme_mode` through FlutterSecureStorage. The Android implementation encrypts the preference using a key protected by Android Keystore. The theme is loaded at startup. The aesthetic accent stays active in both modes.

## Test

```sh
dart format lib test
flutter analyze
flutter test -j 1 -r expanded
```

The lab's database tests use SQLite FFI. The widget tests run at 412 × 915 and 1280 × 800. A desktop-sized widget test is a layout check. Execute the Windows runner on Windows to verify the native desktop target. The theme tests use the secure storage plugin's mock test interface.

## Inspect the Android database

With a debug build running, save an outfit from the Android camera. Extract its private database in Windows PowerShell using the binary-safe command below.

```powershell
cmd /c "adb exec-out run-as com.example.style_ts cat databases/styles.db > styles_android.db"
```

Open the extracted file in DB Browser for SQLite. Run:

```sql
SELECT u.email, o.title, o.category,
       length(o.image) AS bytes,
       hex(substr(o.image, 1, 4)) AS start
FROM outfits o
JOIN users u ON u.id = o.user_id;
```

Camera JPEGs have a nonzero size and begin with `FFD8FF`.
