part of 'sign_in_cubit.dart';

@immutable
abstract class SignInState {}

class SignInInitial extends SignInState {}

class SignInLoading extends SignInState {}

class SignInSuccess extends SignInState {
  final String message;
  final String token;

  SignInSuccess({required this.message, required this.token});
}

class SignInError extends SignInState {
  final String message;

  SignInError({required this.message});
}
