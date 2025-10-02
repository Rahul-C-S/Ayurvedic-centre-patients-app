import 'package:ayurvedic_centre_patients_app/features/patient_list/data/models/patient_model.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/exceptions.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/repositories/patient_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/data_sources/patient_remote_data_source.dart';

class PatientRepositoryImpl implements PatientRepository {
  final PatientRemoteDataSource _remoteDataSource;

  PatientRepositoryImpl({
    required PatientRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<PatientModel>>> getPatients() async {
    try {
      final patients = await _remoteDataSource.getPatients();
      return right(patients);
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
