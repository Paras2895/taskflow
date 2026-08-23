import 'package:assignment/core/services/app_preferences.dart';
import 'package:assignment/presentation/bloc/auth/auth_bloc.dart';
import 'package:assignment/presentation/screens/home_screen.dart';
import 'package:assignment/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    await AppPreferences.init();
    await AppPreferences.clearAll();
  });

  testWidgets('Login flow should navigate to home screen on success',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<AuthBloc>(
              create: (_) => AuthBloc(),
              child: const LoginScreen(),
            ),
          ),
        );

        // Find fields
        final emailField = find.byType(TextFormField).first;
        final passwordField = find.byType(TextFormField).last;

        // Enter credentials
        await tester.enterText(emailField, 'ava.admin@nimbusdigital.test');
        await tester.enterText(passwordField, 'Password123!');

        // Tap login
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        // Should navigate to home
        expect(find.byType(HomeScreen), findsOneWidget);
      });
}