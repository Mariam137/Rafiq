# Firebase Setup Instructions for Pet Care App

## 1. Firebase Console Setup

### Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `pet-care-app` (or your preferred name)
4. Choose whether to enable Google Analytics (recommended)
5. Select or create a Google Analytics account
6. Click "Create project"

### Step 2: Enable Authentication Methods

1. In your Firebase project, go to **Authentication** > **Sign-in method**
2. Enable the following sign-in providers:

#### Email/Password:

- Click on "Email/Password"
- Enable "Email/Password"
- Optionally enable "Email link (passwordless sign-in)"
- Click "Save"

#### Google Sign-In:

- Click on "Google"
- Enable "Google"
- Add your project support email
- Click "Save"

#### Apple Sign-In (for iOS):

- Click on "Apple"
- Enable "Apple"
- Add your Apple Developer Team ID and Key ID (if you have Apple Developer account)
- Click "Save"

### Step 3: Configure Firebase for Android

#### A. Add Android App

1. In Firebase Console, click the Android icon to add Android app
2. Enter Android package name: `com.example.mh` (or your package name from android/app/build.gradle)
3. Enter App nickname: `Pet Care Android`
4. Enter Debug signing certificate SHA-1 (get it using the command below)
5. Click "Register app"

#### B. Get SHA-1 Certificate

Run this command in your project terminal:

```bash
cd android
./gradlew signingReport
```

Copy the SHA1 from the debug keystore.

#### C. Download google-services.json

1. Download the `google-services.json` file
2. Place it in `android/app/` directory of your Flutter project

### Step 4: Configure Firebase for iOS

#### A. Add iOS App

1. In Firebase Console, click the iOS icon to add iOS app
2. Enter iOS bundle ID: `com.example.mh` (from ios/Runner.xcodeproj)
3. Enter App nickname: `Pet Care iOS`
4. Enter App Store ID (if you have one)
5. Click "Register app"

#### B. Download GoogleService-Info.plist

1. Download the `GoogleService-Info.plist` file
2. Open `ios/Runner.xcworkspace` in Xcode
3. Drag the `GoogleService-Info.plist` file into the Runner project in Xcode
4. Make sure "Copy items if needed" is checked
5. Click "Finish"

### Step 5: Configure Firebase for Web (if needed)

#### A. Add Web App

1. In Firebase Console, click the Web icon to add web app
2. Enter App nickname: `Pet Care Web`
3. Check "Also set up Firebase Hosting" if you plan to host
4. Click "Register app"

#### B. Add Firebase configuration

1. Copy the Firebase configuration object
2. Create `web/firebase-options.js` file and add the config
3. Update `web/index.html` to include Firebase scripts

## 2. Flutter Configuration

### Step 1: Install Flutter Firebase CLI

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

### Step 2: Configure Firebase for Flutter

```bash
# Login to Firebase
firebase login

# Configure Firebase for your Flutter project
flutterfire configure
```

This will:

- Generate `firebase_options.dart` file
- Configure platform-specific settings
- Set up Firebase configuration for your project

### Step 3: Update Android Configuration

#### A. Update android/build.gradle (Project level)

Add this to the dependencies block:

```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
    // ... other dependencies
}
```

#### B. Update android/app/build.gradle

Add at the top after other apply statements:

```gradle
apply plugin: 'com.google.gms.google-services'
```

Add to dependencies:

```gradle
dependencies {
    implementation 'com.google.firebase:firebase-analytics'
    // ... other dependencies
}
```

### Step 4: Update iOS Configuration

#### A. Update ios/Runner/Info.plist

Add URL scheme for Google Sign-In:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>REVERSED_CLIENT_ID</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>YOUR_REVERSED_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

Replace `YOUR_REVERSED_CLIENT_ID` with the value from `GoogleService-Info.plist`.

#### B. For Apple Sign-In, add to Info.plist:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>com.example.mh.apple</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.example.mh</string>
        </array>
    </dict>
</array>
```

## 3. Google Sign-In Setup

### Android Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to "APIs & Services" > "Credentials"
4. Create OAuth 2.0 Client ID for Android:
   - Application type: Android
   - Name: Pet Care Android
   - Package name: `com.example.mh`
   - SHA-1 certificate fingerprint: (the one you got earlier)

### iOS Setup

1. In Google Cloud Console, create OAuth 2.0 Client ID for iOS:
   - Application type: iOS
   - Name: Pet Care iOS
   - Bundle ID: `com.example.mh`

## 4. Apple Sign-In Setup (iOS only)

### Requirements:

1. Apple Developer Account ($99/year)
2. Enable "Sign In with Apple" capability in Xcode
3. Configure App ID in Apple Developer Portal

### Steps:

1. In Xcode, select your project
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "Sign In with Apple"
5. In Apple Developer Portal:
   - Go to Certificates, Identifiers & Profiles
   - Select your App ID
   - Enable "Sign In with Apple"
   - Configure domain and email settings

## 5. Firebase Security Rules

### Firestore Rules (when you add Firestore later):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Pet profiles - users can only access their own pets
    match /pets/{petId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.ownerId;
    }
  }
}
```

### Storage Rules (when you add Firebase Storage later):

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 6. Testing

### Test Authentication:

1. Run your Flutter app: `flutter run`
2. Test email/password registration
3. Test email/password login
4. Test Google Sign-In (Android/Web)
5. Test Apple Sign-In (iOS)
6. Test password reset functionality
7. Test logout functionality

### Verify in Firebase Console:

1. Go to Authentication > Users
2. Check that new users appear when they register
3. Verify user data is correctly stored

## 7. Production Considerations

### Security:

1. Set up proper Firebase Security Rules
2. Enable App Check for additional security
3. Set up Firebase Functions for server-side logic
4. Configure rate limiting and abuse prevention

### Performance:

1. Enable Firebase Performance Monitoring
2. Set up Firebase Analytics
3. Configure crash reporting with Firebase Crashlytics

### Deployment:

1. Generate release signing keys for Android
2. Set up App Store Connect for iOS
3. Configure environment-specific Firebase projects (dev/staging/production)

## 8. Common Issues and Solutions

### Issue: SHA-1 certificate mismatch

**Solution:** Make sure you're using the correct SHA-1 certificate for the keystore you're signing with.

### Issue: Google Sign-In not working

**Solution:**

1. Check that OAuth client is properly configured
2. Verify package name matches
3. Make sure google-services.json is in the correct location

### Issue: Apple Sign-In not working

**Solution:**

1. Verify Apple Developer account setup
2. Check that "Sign In with Apple" capability is enabled
3. Ensure App ID is properly configured

### Issue: Firebase not initializing

**Solution:**

1. Run `flutterfire configure` again
2. Check that firebase_options.dart is generated
3. Verify Firebase.initializeApp() is called in main()

Remember to replace all placeholder values (package names, bundle IDs, etc.) with your actual project values!
