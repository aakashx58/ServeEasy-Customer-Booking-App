import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:customer_booking_app/data/models/booking_model.dart';
import 'package:customer_booking_app/features/bookings/bookings_bloc.dart';
import 'package:customer_booking_app/features/bookings/bookings_event.dart';
import 'package:customer_booking_app/features/bookings/bookings_state.dart';
import 'package:customer_booking_app/features/connectivity/connectivity_cubit.dart';
import 'package:customer_booking_app/presentation/screens/bookings_screen.dart';
import 'package:customer_booking_app/presentation/widgets/state_views.dart';

class MockBookingsBloc extends MockBloc<BookingsEvent, BookingsState>
    implements BookingsBloc {}

class MockConnectivityCubit extends MockCubit<ConnectivityState>
    implements ConnectivityCubit {}

void main() {
  late MockBookingsBloc bookingsBloc;
  late MockConnectivityCubit connectivityCubit;

  setUp(() {
    bookingsBloc = MockBookingsBloc();
    connectivityCubit = MockConnectivityCubit();
    when(
      () => connectivityCubit.state,
    ).thenReturn(const ConnectivityState(isOnline: true));
  });

  Widget buildSubject() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<BookingsBloc>.value(value: bookingsBloc),
          BlocProvider<ConnectivityCubit>.value(value: connectivityCubit),
        ],
        child: const BookingsScreen(),
      ),
    );
  }

  testWidgets('BookingsScreen shows loading shimmer state', (tester) async {
    when(
      () => bookingsBloc.state,
    ).thenReturn(const BookingsState(status: BookingsLoadStatus.loading));

    await tester.pumpWidget(buildSubject());
    expect(find.byType(LoadingShimmerList), findsOneWidget);
  });

  testWidgets('BookingsScreen shows error state with Retry button', (
    tester,
  ) async {
    when(() => bookingsBloc.state).thenReturn(
      const BookingsState(
        status: BookingsLoadStatus.error,
        errorMessage: 'Server unavailable',
      ),
    );

    await tester.pumpWidget(buildSubject());
    expect(find.text('Server unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('BookingsScreen shows upcoming bookings when loaded', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 1);
    when(() => bookingsBloc.state).thenReturn(
      BookingsState(
        status: BookingsLoadStatus.loaded,
        bookings: [
          BookingModel(
            id: 'bk-101',
            serviceId: 'svc-1',
            serviceName: 'Deep Home Cleaning',
            providerName: 'SparklePro Cleaners',
            date: '2026-12-03',
            slotLabel: '10:00 - 11:00',
            price: 79,
            status: BookingStatus.confirmed,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      ),
    );

    await tester.pumpWidget(buildSubject());
    expect(find.text('Deep Home Cleaning'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
  });
}
