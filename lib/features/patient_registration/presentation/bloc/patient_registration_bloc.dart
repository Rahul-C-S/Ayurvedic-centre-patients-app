import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ayurvedic_centre_patients_app/core/use_case/use_case.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/get_treatments.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/get_branches.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/register_patient.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_event.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_state.dart';

class PatientRegistrationBloc
    extends Bloc<PatientRegistrationEvent, PatientRegistrationState> {
  final GetTreatments _getTreatments;
  final GetBranches _getBranches;
  final RegisterPatient _registerPatient;

  PatientRegistrationBloc({
    required GetTreatments getTreatments,
    required GetBranches getBranches,
    required RegisterPatient registerPatient,
  })  : _getTreatments = getTreatments,
        _getBranches = getBranches,
        _registerPatient = registerPatient,
        super(PatientRegistrationInitial()) {
    on<PatientRegistrationEvent>((event, emit) => emit(PatientRegistrationLoading()));
    on<FetchTreatmentsAndBranches>(_onFetchTreatmentsAndBranches);
    on<RegisterPatientEvent>(_onRegisterPatient);
  }

  Future<void> _onFetchTreatmentsAndBranches(
    FetchTreatmentsAndBranches event,
    Emitter<PatientRegistrationState> emit,
  ) async {
    final treatmentsResult = await _getTreatments(const NoParams());
    final branchesResult = await _getBranches(const NoParams());

    treatmentsResult.fold(
      (failure) => emit(TreatmentsAndBranchesFailure(failure.message)),
      (treatments) {
        branchesResult.fold(
          (failure) => emit(TreatmentsAndBranchesFailure(failure.message)),
          (branches) => emit(TreatmentsAndBranchesLoaded(
            treatments: treatments,
            branches: branches,
          )),
        );
      },
    );
  }

  Future<void> _onRegisterPatient(
    RegisterPatientEvent event,
    Emitter<PatientRegistrationState> emit,
  ) async {
    final result = await _registerPatient(event.params);

    result.fold(
      (failure) => emit(PatientRegistrationFailure(failure.message)),
      (message) => emit(PatientRegistrationSuccess(message)),
    );
  }
}
