# GoLive Host App

Host-only Flutter app for mobile game streamers.

## What this app does

- Creates a stream through the Spring Boot backend.
- Gets a LiveKit host token.
- Connects to LiveKit.
- Starts mobile screen sharing.
- Reads and sends live chat messages through Spring WebSocket/STOMP.
- Ends the stream.

Viewers still use the React web app.

## Setup

1. Install Flutter.
2. Extract this zip.
3. From the project folder run:

```bash
flutter create --platforms android,ios .
flutter pub get
cp .env.example .env
flutter run
```

## Localhost notes

Android emulator cannot use `localhost` to reach your laptop backend. Use:

```txt
http://10.0.2.2:8080/api
ws://10.0.2.2:7880
```

Physical Android phone must use your computer LAN IP, for example:

```txt
http://192.168.1.20:8080/api
ws://192.168.1.20:7880
```

## Android screen sharing

Android is the first target. The app uses LiveKit's `setScreenShareEnabled(true)`.

## iOS screen sharing

iOS needs a ReplayKit Broadcast Extension to capture the screen while the user is outside the app/game. The shared Dart architecture is included, but iOS native ReplayKit setup must be added in Xcode after running `flutter create --platforms ios .`.

## Backend expected endpoints

```txt
POST  /api/streams
GET   /api/streams/{streamId}
PATCH /api/streams/{streamId}/start    header: X-Host-Key
PATCH /api/streams/{streamId}/end      header: X-Host-Key
POST  /api/livekit/token
WS    /api/ws
```

LiveKit token request:

```json
{
  "stream_id": "uuid",
  "role": "HOST",
  "host_key": "secret"
}
```
