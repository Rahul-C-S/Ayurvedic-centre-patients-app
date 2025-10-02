import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ayurvedic_centre_patients_app/core/services/api/http_service.dart';
import 'package:ayurvedic_centre_patients_app/core/services/storage/secure_storage_service.dart';

// Auth Feature
import 'package:ayurvedic_centre_patients_app/core/common/cubits/auth/auth_cubit.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/data_sources/auth_remote_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/data_sources/auth_local_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/login.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/get_local_user.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/domain/use_cases/logout.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/bloc/auth_bloc.dart';

// Patient List Feature
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/data_sources/patient_remote_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/repositories/patient_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/data/repositories/patient_repository_impl.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/use_cases/fetch_patients.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_bloc.dart';

// Patient Registration Feature
import 'package:ayurvedic_centre_patients_app/features/patient_registration/data/data_sources/patient_registration_remote_data_source.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/repositories/patient_registration_repository.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/data/repositories/patient_registration_repository_impl.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/get_treatments.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/get_branches.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/register_patient.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_bloc.dart';

part 'injection_container_main.dart';