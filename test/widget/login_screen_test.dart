import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:customer_booking_app/features/auth/auth_bloc.dart';
import 'package:customer_booking_app/features/auth/auth_event.dart';
import 'package:customer_booking_app/features/auth/auth_state.dart';
import 'package:customer_booking_app/presentation/screens/login_screen.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const LoginRequested(email: '', password: ''));
  });

  testWidgets('LoginScreen validates email and 8-char password', (
    tester,
  ) async {
    final authBloc = MockAuthBloc();
    when(() => authBloc.state).thenReturn(const AuthUnauthenticated());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const LoginScreen(),
        ),
      ),
    );

    // Submit empty form
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Enter invalid email and short password
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'invalid-email',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'short',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    verifyNever(() => authBloc.add(any()));

    // Enter valid credentials
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'customer@serveeasy.app',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pump();

    verify(
      () => authBloc.add(
        const LoginRequested(
          email: 'customer@serveeasy.app',
          password: 'password123',
        ),
      ),
    ).called(1);
  });
}
