import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/login.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/get_local_user.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/logout.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:ayurvedic_centre_patients_app/core/common/cubits/auth/auth_cubit.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Login _login;
  final GetLocalUser _getLocalUser;
  final Logout _logout;
  final AuthCubit _authCubit;

  AuthBloc({
    required Login login,
    required GetLocalUser getLocalUser,
    required Logout logout,
    required AuthCubit authCubit,
  })  : _login = login,
        _getLocalUser = getLocalUser,
        _logout = logout,
        _authCubit = authCubit,
        super(AuthInitial()) {
    on<AuthEvent>((event, emit) => emit(AuthLoading()));
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthFetchLocalUser>(_onFetchLocalUser);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _login(LoginParams(
      username: event.username,
      password: event.password,
    ));

    result.fold(
      (failure) => emit(AuthFailure(message: failure.message)),
      (loginResponse) {
        _authCubit.updateUser(loginResponse.userDetails);
        emit(AuthSuccess(user: loginResponse.userDetails));
      },
    );
  }

  Future<void> _onFetchLocalUser(
    AuthFetchLocalUser event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _getLocalUser(const NoParams());

    result.fold(
      (failure) => emit(AuthFailure(message: failure.message)),
      (user) {
        if (user != null) {
          _authCubit.updateUser(user);
          emit(AuthSuccess(user: user));
        } else {
          _authCubit.updateUser(null);
          emit(AuthUnauthenticated());
        }
      },
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _logout(const NoParams());

    result.fold(
      (failure) {
        _authCubit.updateUser(null);
        emit(LogoutFailure());
      },
      (_) {
        _authCubit.updateUser(null);
        emit(LogoutSuccess());
      },
    );
  }
}
