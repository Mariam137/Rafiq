@echo off
echo Installing Firebase CLI and FlutterFire CLI...
npm install -g firebase-tools
dart pub global activate flutterfire_cli

echo.
echo Logging into Firebase...
firebase login

echo.
echo Configuring FlutterFire for your project...
echo This will generate firebase_options.dart and configure platform-specific settings
flutterfire configure

echo.
echo Getting Android SHA-1 certificate...
echo Copy this SHA-1 and add it to your Firebase project in the console:
cd android
gradlew.bat signingReport | findstr SHA1
cd ..

echo.
echo Installing Flutter packages...
flutter pub get

echo.
echo Setup complete! Next steps:
echo 1. Add the SHA-1 certificate to your Firebase project
echo 2. Download google-services.json and place it in android/app/
echo 3. Download GoogleService-Info.plist and add it to iOS project in Xcode
echo 4. Update android/build.gradle and android/app/build.gradle with Google Services plugin
echo 5. Configure sign-in methods in Firebase Console
echo.
echo See FIREBASE_SETUP.md for detailed instructions.
pause
