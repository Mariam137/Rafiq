import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../onboarding/onboarding_screen.dart';
import '../auth/login_screen.dart';
import '../screens/home_screen.dart';
import '../widgets/loading_screen.dart';
import '../debug/debug_auth_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        print('AuthWrapper - Connection state: ${snapshot.connectionState}');
        print('AuthWrapper - Has data: ${snapshot.hasData}');
        print('AuthWrapper - User: ${snapshot.data?.email}');

        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen(message: 'Checking authentication...');
        }

        // User is signed in
        if (snapshot.hasData && snapshot.data != null) {
          print('AuthWrapper - User is signed in: ${snapshot.data!.email}');
          return FutureBuilder<bool>(
            future: AuthService().hasCompletedOnboarding(),
            builder: (context, onboardingSnapshot) {
              print(
                'AuthWrapper - Onboarding completed: ${onboardingSnapshot.data}',
              );

              if (onboardingSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const LoadingScreen(
                  message: 'Setting up your account...',
                );
              }

              // If user hasn't completed onboarding, show onboarding
              if (!(onboardingSnapshot.data ?? false)) {
                print('AuthWrapper - Showing onboarding screen');
                return const OnboardingScreen();
              }

              // User is authenticated and has completed onboarding
              print('AuthWrapper - Navigating to home screen');
              return const HomeScreen();
            },
          );
        }

        // User is not signed in
        print('AuthWrapper - User is not signed in');
        return FutureBuilder<bool>(
          future: AuthService().hasCompletedOnboarding(),
          builder: (context, onboardingSnapshot) {
            if (onboardingSnapshot.connectionState == ConnectionState.waiting) {
              return const LoadingScreen(message: 'Loading app...');
            }

            // If user hasn't seen onboarding, show onboarding
            if (!(onboardingSnapshot.data ?? false)) {
              return const OnboardingScreen();
            }

            // User has seen onboarding but is not signed in
            return const LoginScreen();
          },
        );
      },
    );
  }
}
