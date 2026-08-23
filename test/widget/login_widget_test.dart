import 'package:assignment/presentation/bloc/auth/auth_bloc.dart';
import 'package:assignment/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';


class MockAuthBloc extends AuthBloc {
  MockAuthBloc() : super();
}

void main() {
  testWidgets('Login form validation should work', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>(
          create: (_) => MockAuthBloc(),
          child: const LoginScreen(),
        ),
      ),
    );

    // Find email and password fields
    final emailField = find.byType(TextFormField).first;
    final passwordField = find.byType(TextFormField).last;

    // Enter invalid email
    await tester.enterText(emailField, 'invalid');
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Should show error
    expect(find.text('Please enter a valid email'), findsOneWidget);

    // Enter valid email
    await tester.enterText(emailField, 'test@example.com');
    await tester.pump();

    // Error should be gone
    expect(find.text('Please enter a valid email'), findsNothing);
  });
}