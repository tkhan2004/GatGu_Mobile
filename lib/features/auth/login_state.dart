import 'package:equatable/equatable.dart';
import 'package:drowsiness_detection_app/data/models/user_model.dart';

/// Login state
abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class LoginInitial extends LoginState {}

/// Loading state
class LoginLoading extends LoginState {}

/// Success state
class LoginSuccess extends LoginState {
  final UserModel user;

  const LoginSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

/// Error state
class LoginError extends LoginState {
  final String message;

  const LoginError(this.message);

  @override
  List<Object?> get props => [message];
}
