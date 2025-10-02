import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/repositories/patient_registration_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/data/data_sources/patient_registration_remote_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/data/models/treatment_model.dart';
import 'package:ayurvedic_centre_patients_app/core/common/models/branch_model.dart';

class PatientRegistrationRepositoryImpl
    implements PatientRegistrationRepository {
  final PatientRegistrationRemoteDataSource _remoteDataSource;

  PatientRegistrationRepositoryImpl({
    required PatientRegistrationRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<TreatmentModel>>> getTreatments() async {
    try {
      final treatments = await _remoteDataSource.getTreatments();
      return right(treatments);
    } on ServerException catch (e) {
      return left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BranchModel>>> getBranches() async {
    try {
      final branches = await _remoteDataSource.getBranches();
      return right(branches);
    } on ServerException catch (e) {
      return left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> registerPatient({
    required String name,
    required String executive,
    required String payment,
    required String phone,
    required String address,
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
    required String dateNdTime,
    required String male,
    required String female,
    required int branch,
    required String treatments,
  }) async {
    try {
      final result = await _remoteDataSource.registerPatient(
        name: name,
        executive: executive,
        payment: payment,
        phone: phone,
        address: address,
        totalAmount: totalAmount,
        discountAmount: discountAmount,
        advanceAmount: advanceAmount,
        balanceAmount: balanceAmount,
        dateNdTime: dateNdTime,
        male: male,
        female: female,
        branch: branch,
        treatments: treatments,
      );
      return right(result);
    } on ServerException catch (e) {
      return left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return left(NetworkFailure(e.message));
    } on AppException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
