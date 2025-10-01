import 'package:flutter_dotenv/flutter_dotenv.dart';

class Endpoints {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'https://flutter-amr.noviindus.in/api/';

  // Auth endpoints
  static String get login => '${baseUrl}Login';

  // Patient endpoints
  static String get patientList => '${baseUrl}PatientList';
  static String get patientUpdate => '${baseUrl}PatientUpdate';

  // Treatment endpoints
  static String get treatmentList => '${baseUrl}TreatmentList';

  // Branch endpoints
  static String get branchList => '${baseUrl}BranchList';
}
