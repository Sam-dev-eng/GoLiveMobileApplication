# Android setup

After extraction run:

```bash
flutter create --platforms android .
```

Then add these permissions to `android/app/src/main/AndroidManifest.xml` if Flutter/LiveKit does not add them automatically:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION" />
```

Screen sharing will trigger Android MediaProjection permission when `setScreenShareEnabled(true)` is called.
