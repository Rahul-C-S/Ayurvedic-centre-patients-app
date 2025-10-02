import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/route_names.dart';
import 'package:ayurvedic_centre_patients_app/core/common/widgets/loading_widget.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/domain/entities/patient.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_bloc.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_event.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_state.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/widgets/patient_list_item.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/widgets/empty_patient_list.dart';

class PatientListPage extends StatefulWidget {
  const PatientListPage({super.key});

  @override
  State<PatientListPage> createState() => _PatientListPageState();
}

class _PatientListPageState extends State<PatientListPage> {
  String _selectedSortOption = 'Date';
  final List<String> _sortOptions = ['Date', 'Name', 'ID', 'Payment'];

  @override
  void initState() {
    super.initState();
    context.read<PatientListBloc>().add(FetchPatientList());
  }

  List<Patient> _sortPatients(List<Patient> patients) {
    final sortedList = List<Patient>.from(patients);

    switch (_selectedSortOption) {
      case 'Date':
        sortedList.sort((a, b) {
          try {
            final dateA = DateTime.parse(a.dateNdTime);
            final dateB = DateTime.parse(b.dateNdTime);
            return dateB.compareTo(dateA); // Newest first
          } catch (e) {
            return 0;
          }
        });
        break;
      case 'Name':
        sortedList.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'ID':
        sortedList.sort((a, b) => b.id.compareTo(a.id)); // Highest ID first
        break;
      case 'Payment':
        sortedList.sort((a, b) => a.payment.compareTo(b.payment));
        break;
    }

    return sortedList;
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ..._sortOptions.map((option) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option),
              trailing: _selectedSortOption == option
                  ? const Icon(Icons.check, color: Color(0xFF006837))
                  : null,
              onTap: () {
                setState(() {
                  _selectedSortOption = option;
                });
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showBookingDetails(Patient patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Booking Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _buildDetailRow('Patient ID', '#${patient.id}'),
                _buildDetailRow('Name', patient.name),
                _buildDetailRow('Phone', patient.phone),
                _buildDetailRow('Address', patient.address),
                if (patient.patientDetailsSet.isNotEmpty)
                  _buildDetailRow('Treatment', patient.patientDetailsSet.first.treatmentName),
                _buildDetailRow('Branch', patient.branch.name),
                _buildDetailRow('User', patient.user),
                _buildDetailRow('Payment', patient.payment),
                _buildDetailRow('Total Amount', '₹${patient.totalAmount}'),
                _buildDetailRow('Discount', '₹${patient.discountAmount}'),
                _buildDetailRow('Advance', '₹${patient.advanceAmount}'),
                _buildDetailRow('Balance', '₹${patient.balanceAmount}'),
                _buildDetailRow('Date & Time', patient.dateNdTime),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF006837).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_add,
                  color: Color(0xFF006837),
                ),
              ),
              title: const Text(
                'New Registration',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('A new patient has been registered'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: null,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 8,
                      minHeight: 8,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: _showNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F1F1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for treatments',
                        hintStyle: TextStyle(
                          color: Colors.black.withValues(alpha: 0.3),
                          fontSize: 16,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF006837),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Search',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sort By Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sort by :',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                InkWell(
                  onTap: _showSortOptions,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.2),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _selectedSortOption,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: Colors.black.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.black.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: BlocBuilder<PatientListBloc, PatientListState>(
        builder: (context, state) {
          if (state is PatientListLoading) {
            return const LoadingWidget(message: 'Loading patients...');
          }

          if (state is PatientListFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<PatientListBloc>().add(FetchPatientList());
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PatientListSuccess) {
            if (state.patients.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<PatientListBloc>().add(RefreshPatientList());
                },
                child: const SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 600,
                    child: EmptyPatientList(),
                  ),
                ),
              );
            }

            final sortedPatients = _sortPatients(state.patients);

            return RefreshIndicator(
              onRefresh: () async {
                context.read<PatientListBloc>().add(RefreshPatientList());
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: sortedPatients.length,
                itemBuilder: (context, index) {
                  final patient = sortedPatients[index];
                  return PatientListItem(
                    patient: patient,
                    index: index,
                    onViewDetails: () => _showBookingDetails(patient),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FloatingActionButton(
            onPressed: () {
              context.go(RouteNames.patientRegistration);
            },
            backgroundColor: const Color(0xFF006837),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Register Now',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
