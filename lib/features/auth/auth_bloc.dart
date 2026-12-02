import 'package:bloc/bloc.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/booking_ws_client.dart';
import '../../core/platform/keychain_channel.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._authRepository,
    required this._keychainChannel,
    required this._wsClient,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<SessionExpired>(_onSessionExpired);
  }

  final AuthRepository _authRepository;
  final KeychainChannel _keychainChannel;
  final BookingWsClient _wsClient;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.restoreSession();
      if (user != null) {
        final token = await _keychainChannel.readToken();
        _wsClient.connect(token);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final auth = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      _wsClient.connect(auth.accessToken);
      emit(AuthAuthenticated(user: auth.user));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Login failed: $e'));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final auth = await _authRepository.register(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      _wsClient.connect(auth.accessToken);
      emit(AuthAuthenticated(user: auth.user));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Registration failed: $e'));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _wsClient.disconnect();
    await _authRepository.logout();
    emit(const AuthUnauthenticated());
  }

  Future<void> _onSessionExpired(
    SessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    _wsClient.disconnect();
    await _authRepository.logout();
    emit(
      const AuthUnauthenticated(
        message: 'Your session has expired. Please sign in again.',
      ),
    );
  }
}
