# Agora Video Call App

A Flutter video calling app using Agora SDK and REST API, following Clean Architecture, BLoC (Cubit), and MVVM patterns.

## Features

- **Authentication**: Login with email/password using reqres.in API
- **User List**: Display users with avatar and full name, with offline caching
- **Video Calling**: Real-time video calls with Agora SDK
- **Clean Architecture**: Domain, Data, and Presentation layers
- **State Management**: BLoC (Cubit) pattern
- **MVVM Pattern**: Each screen has View + ViewModel
- **Local Caching**: SharedPreferences for offline support
- **Pull-to-Refresh**: Update user list with fresh data

## Tech Stack

- **Flutter**: Latest stable version
- **State Management**: BLoC (Cubit)
- **Architecture**: Clean Architecture + MVVM
- **Video SDK**: Agora RTC Engine
- **HTTP Client**: http package
- **Local Storage**: SharedPreferences
- **Dependency Injection**: GetIt
- **Image Loading**: Cached Network Image

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / Xcode
- Agora.io account

### 2. Agora SDK Setup

1. Create an account at [Agora.io](https://www.agora.io/)
2. Create a new project and get your App ID
3. Replace `YOUR_AGORA_APP_ID` in `lib/core/constants/app_constants.dart` with your actual App ID

```dart
static const String agoraAppId = 'YOUR_ACTUAL_AGORA_APP_ID';
```

### 3. Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

### 4. Run the App

```bash
flutter run
```

## Demo Credentials

The app comes with demo credentials pre-filled in the login form:

- **Email**: `eve.holt@reqres.in`
- **Password**: `cityslicka`

**Note**: The login form automatically pre-fills these demo credentials for easy testing. Users stay logged in between app sessions until they explicitly logout.

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App constants
│   ├── errors/            # Error handling
│   ├── network/           # Network utilities
│   ├── utils/             # Utility functions
│   └── di/                # Dependency injection
├── domain/
│   ├── entities/          # Business entities
│   ├── repositories/      # Repository interfaces
│   └── usecases/          # Business logic
├── data/
│   ├── datasources/       # Data sources (API, Local)
│   ├── models/            # Data models
│   └── repositories/      # Repository implementations
└── presentation/
    ├── bloc/              # BLoC state management
    ├── pages/             # UI screens
    └── widgets/           # Reusable widgets
```

## Key Features Implementation

### Authentication
- Email/password validation
- API integration with reqres.in
- Token caching for session management
- Persistent login (users stay logged in)
- Pre-filled demo credentials for easy testing
- Logout functionality

### User List
- Fetch users from API
- Offline caching with SharedPreferences
- Pull-to-refresh functionality
- Error handling and retry mechanism

### Video Calling
- Agora SDK integration
- 1-to-1 video calling (not group calls)
- Draggable local video view
- Camera and microphone permissions
- Mute/unmute audio
- Enable/disable video


### App Lifecycle
- Custom splash screen
- Orientation support
- Background/foreground handling
- Permission management

## Permissions

### Android
- Camera
- Microphone
- Internet
- Network state

### iOS
- Camera usage
- Microphone usage

## Development Notes

- The app follows Clean Architecture principles
- Each feature has its own BLoC for state management
- MVVM pattern is implemented with ViewModels wrapping Cubits
- Error handling is centralized with custom Failure classes
- Network and cache layers are properly separated

## Testing

The app includes proper error handling and can be tested with:
- Network connectivity issues
- Invalid credentials
- Permission denials
- API failures

## Troubleshooting

### Agora SDK Issues

#### 1. Invalid Token Error (errInvalidToken)
If you encounter `errInvalidToken` error, this means your Agora project has App Certificate enabled. Here are the solutions:

**Option 1: Use a Different App ID**
1. Create a new project in Agora Console
2. Don't enable App Certificate
3. Replace the App ID in `lib/core/constants/app_constants.dart`

**Option 2: Implement Token Generation (Production)**
1. Set up a server to generate Agora tokens
2. Update `AgoraTokenService` to call your server
3. Set `useTestMode = false` in constants

### Common Solutions

1. **Clean and Rebuild**: 
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Check Agora App ID**: Ensure your Agora App ID is correct in `app_constants.dart`

3. **Permissions**: Make sure camera and microphone permissions are granted

4. **Device Compatibility**: Test on a physical device for better results

### Video Call Features

#### 1-to-1 Video Calling
- The app is designed for 1-to-1 video calls only
- Remote video takes full screen
- Local video is displayed as a small draggable window

#### Draggable Local Video
- Local video view can be dragged around the screen
- Visual feedback when dragging (blue border)
- Automatically stays within screen bounds
- Size: 120x160 pixels

#### Control Features
- **Mute/Unmute**: Toggle microphone on/off with visual feedback
- **Video On/Off**: Toggle camera on/off with visual feedback
- **Real-time State**: All controls show current state in app bar and buttons
- **Debug Logging**: Comprehensive logging for troubleshooting

#### Video State Management
- **Camera Off Placeholder**: Shows proper "Camera Off" message instead of stuck frame
- **Remote User States**: Tracks and displays remote user's video/audio states
- **Visual Feedback**: Orange icons in app bar show remote user's states onlyaring
- **Source Type Handling**: Properly switches between camera and screen share video sources

## Production Considerations

- Replace demo Agora App ID with production credentials
- Implement proper token generation for Agora
- Add proper error logging
- Implement analytics
- Add crash reporting
- Set up CI/CD pipeline
