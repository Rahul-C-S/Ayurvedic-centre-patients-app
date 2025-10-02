import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/use_cases/fetch_patients.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_event.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_state.dart';

class PatientListBloc extends Bloc<PatientListEvent, PatientListState> {
  final FetchPatients _fetchPatients;

  PatientListBloc({
    required FetchPatients fetchPatients,
  })  : _fetchPatients = fetchPatients,
        super(PatientListInitial()) {
    on<PatientListEvent>((event, emit) => emit(PatientListLoading()));
    on<FetchPatientList>(_onFetchPatientList);
    on<RefreshPatientList>(_onRefreshPatientList);
  }

  Future<void> _onFetchPatientList(
    FetchPatientList event,
    Emitter<PatientListState> emit,
  ) async {
    final result = await _fetchPatients(const NoParams());

    result.fold(
      (failure) => emit(PatientListFailure(message: failure.message)),
      (patients) => emit(PatientListSuccess(patients: patients)),
    );
  }

  Future<void> _onRefreshPatientList(
    RefreshPatientList event,
    Emitter<PatientListState> emit,
  ) async {
    final result = await _fetchPatients(const NoParams());

    result.fold(
      (failure) => emit(PatientListFailure(message: failure.message)),
      (patients) => emit(PatientListSuccess(patients: patients)),
    );
  }
}
