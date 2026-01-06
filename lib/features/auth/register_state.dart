import 'package:equatable/equatable.dart';
import 'package:drowsiness_detection_app/data/models/user_model.dart';

/// Register state
abstract class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class RegisterInitial extends RegisterState {}

/// Loading state
class RegisterLoading extends RegisterState {}

/// Success state
class RegisterSuccess extends RegisterState {
  final UserModel user;

  const RegisterSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

/// Error state
class RegisterError extends RegisterState {
  final String message;

  const RegisterError(this.message);

  @override
  List<Object?> get props => [message];
}
