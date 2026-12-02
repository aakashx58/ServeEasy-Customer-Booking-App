import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';

class ConnectivityState extends Equatable {
  const ConnectivityState({required this.isOnline});

  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

/// Tracks device network connectivity and exposes online/offline transitions.
class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity(),
      super(const ConnectivityState(isOnline: true)) {
    _init();
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> _init() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateFromResults(results);
      _subscription = _connectivity.onConnectivityChanged.listen(
        _updateFromResults,
      );
    } catch (_) {
      // Default to online in headless test environments.
    }
  }

  void _updateFromResults(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online != state.isOnline) {
      emit(ConnectivityState(isOnline: online));
    }
  }

  /// Allows tests or debug toggles to simulate offline/online transitions.
  void setOnlineForTest(bool online) {
    emit(ConnectivityState(isOnline: online));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
