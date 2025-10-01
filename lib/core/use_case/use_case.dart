import 'package:fpdart/fpdart.dart';
import 'package:ayurvedic_centre_patients_app/core/errors/failures.dart';

abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams {
  const NoParams();
}
