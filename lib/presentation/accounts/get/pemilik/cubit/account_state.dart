part of 'account_cubit.dart';

@immutable
abstract class PemilikAccountState {}

class PemilikAccountInitial extends PemilikAccountState {}

class PemilikAccountLoading extends PemilikAccountState {}

class PemilikAccountSuccess extends PemilikAccountState {
  final Account account;

  PemilikAccountSuccess({required this.account});
}

class PemilikAccountError extends PemilikAccountState {
  final String message;

  PemilikAccountError({required this.message});
}
