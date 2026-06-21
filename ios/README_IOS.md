# iOS setup

After extraction run:

```bash
flutter create --platforms ios .
```

iOS screen sharing while outside the app requires a ReplayKit Broadcast Extension. This cannot be fully generated from Dart alone. Add it in Xcode:

1. Open `ios/Runner.xcworkspace`.
2. File > New > Target.
3. Choose Broadcast Upload Extension.
4. Configure it to use LiveKit's iOS broadcast extension integration.

The shared Flutter architecture is ready, but iOS system screen capture needs this native extension.
