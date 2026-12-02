import 'package:equatable/equatable.dart';

abstract class BaseState extends Equatable {
  @override
  List<Object?> get props => [];
}

// Loading state
class LoadingState extends BaseState {
  @override
  List<Object?> get props => [];
}

// Loaded state - generic
class LoadedState<T> extends BaseState {
  final T data;

  LoadedState(this.data);

  @override
  List<Object?> get props => [data];
}

// Error state
class ErrorState extends BaseState {
  final String message;

  ErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

// Initial state
class InitialState extends BaseState {
  @override
  List<Object?> get props => [];
}
