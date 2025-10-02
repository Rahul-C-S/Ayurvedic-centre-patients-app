part of 'auth_cubit.dart';

abstract class AuthCubitState {}

class AuthCubitInitial extends AuthCubitState {}

class AuthCubitLoggedIn extends AuthCubitState {
  final User user;

  AuthCubitLoggedIn({required this.user});
}

class AuthCubitLoggedOut extends AuthCubitState {}
