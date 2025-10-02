import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/entities/user.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthCubitState> {
  AuthCubit() : super(AuthCubitInitial());

  void updateUser(User? user) {
    if (user != null) {
      emit(AuthCubitLoggedIn(user: user));
    } else {
      emit(AuthCubitLoggedOut());
    }
  }
}
