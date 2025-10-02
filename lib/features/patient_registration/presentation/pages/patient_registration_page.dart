import 'package:ayurvedic_centre_patients_app/config/theme/app_colors.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ayurvedic_centre_patients_app/core/common/widgets/loading_widget.dart';
import 'package:ayurvedic_centre_patients_app/core/common/widgets/common_app_bar.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/entities/treatment.dart';
import 'package:ayurvedic_centre_patients_app/core/common/entities/branch.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_bloc.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_event.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_state.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/domain/use_cases/register_patient.dart';
import 'package:ayurvedic_centre_patients_app/core/services/pdf/pdf_service.dart';

class PatientRegistrationPage extends StatefulWidget {
  const PatientRegistrationPage({super.key});

  @override
  State<PatientRegistrationPage> createState() => _PatientRegistrationPageState();
}

class _PatientRegistrationPageState extends State<PatientRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _discountController = TextEditingController();
  final _advanceController = TextEditingController();

  String? _selectedPayment;
  Branch? _selectedBranch;
  DateTime? _selectedDate;
  String? _selectedHour;
  String? _selectedMinute;
  String _selectedLocation = 'Kozhikode';

  final List<String> _paymentOptions = ['Cash', 'Card', 'UPI'];
  final List<String> _locations = ['Kozhikode', 'Kannur', 'Kochi', 'Thrissur', 'Palakkad'];
  final List<String> _hours = [
    ...List.generate(12, (index) => '${(index + 1).toString().padLeft(2, '0')} AM'),
    ...List.generate(12, (index) => '${(index + 1).toString().padLeft(2, '0')} PM'),
  ];
  final List<String> _minutes = List.generate(60, (index) => index.toString().padLeft(2, '0'));

  List<Treatment> _treatments = [];
  List<Branch> _branches = [];
  Map<int, Map<String, int>> _selectedTreatments = {}; // treatmentId -> {male: count, female: count}

  @override
  void initState() {
    super.initState();
    context.read<PatientRegistrationBloc>().add(FetchTreatmentsAndBranches());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _totalAmountController.dispose();
    _discountController.dispose();
    _advanceController.dispose();
    super.dispose();
  }

  void _updateTotalAmount() {
    double total = 0;
    for (final entry in _selectedTreatments.entries) {
      final treatment = _treatments.firstWhere((t) => t.id == entry.key);
      final price = double.tryParse(treatment.price) ?? 0;
      final maleCount = entry.value['male'] ?? 0;
      final femaleCount = entry.value['female'] ?? 0;
      final totalCount = maleCount + femaleCount;
      total += price * totalCount;
    }
    _totalAmountController.text = total.toStringAsFixed(0);
  }

  double get _calculatedBalance {
    final total = double.tryParse(_totalAmountController.text) ?? 0;
    final discount = double.tryParse(_discountController.text) ?? 0;
    final advance = double.tryParse(_advanceController.text) ?? 0;
    return total - discount - advance;
  }

  void _showDatePicker() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (!mounted) return;

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  String _formatDateTime() {
    if (_selectedDate == null) return '';
    final dateStr = DateFormat('dd/MM/yyyy').format(_selectedDate!);
    final hourWithAmPm = _selectedHour ?? '';
    final minute = _selectedMinute ?? '';
    if (hourWithAmPm.isEmpty || minute.isEmpty) return dateStr;

    // Extract hour and AM/PM from the selected hour (e.g., "10 AM" -> "10" and "AM")
    final parts = hourWithAmPm.split(' ');
    final hour = parts[0];
    final amPm = parts.length > 1 ? parts[1] : '';

    return '$dateStr-$hour:$minute $amPm';
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedBranch == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a branch')),
        );
        return;
      }

      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select treatment date')),
        );
        return;
      }

      if (_selectedHour == null || _selectedMinute == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select treatment time (hour and minute)')),
        );
        return;
      }

      if (_selectedTreatments.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one treatment')),
        );
        return;
      }

      final treatmentIds = _selectedTreatments.keys.join(',');

      // Build male and female treatment ID lists
      final List<int> maleTreatmentIds = [];
      final List<int> femaleTreatmentIds = [];

      _selectedTreatments.forEach((treatmentId, counts) {
        final maleCount = counts['male'] ?? 0;
        final femaleCount = counts['female'] ?? 0;

        if (maleCount > 0) {
          maleTreatmentIds.add(treatmentId);
        }
        if (femaleCount > 0) {
          femaleTreatmentIds.add(treatmentId);
        }
      });

      final params = RegisterPatientParams(
        name: _nameController.text.trim(),
        executive: 'Admin', // Default executive
        payment: _selectedPayment ?? 'Cash',
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        totalAmount: double.tryParse(_totalAmountController.text) ?? 0,
        discountAmount: double.tryParse(_discountController.text) ?? 0,
        advanceAmount: double.tryParse(_advanceController.text) ?? 0,
        balanceAmount: _calculatedBalance,
        dateNdTime: _formatDateTime(),
        male: maleTreatmentIds.join(','),
        female: femaleTreatmentIds.join(','),
        branch: _selectedBranch!.id,
        treatments: treatmentIds,
      );

      context.read<PatientRegistrationBloc>().add(RegisterPatientEvent(params));
    }
  }

  Future<void> _generateAndViewPdf() async {
    final pdfService = PdfService();

    // Prepare treatments list for PDF
    final treatmentsList = _selectedTreatments.entries.map((entry) {
      final treatment = _treatments.firstWhere((t) => t.id == entry.key);
      final maleCount = entry.value['male'] ?? 0;
      final femaleCount = entry.value['female'] ?? 0;
      final price = double.tryParse(treatment.price) ?? 0;
      final totalCount = maleCount + femaleCount;
      final totalPrice = price * totalCount;

      return {
        'name': treatment.name,
        'male': maleCount,
        'female': femaleCount,
        'price': totalPrice.toStringAsFixed(0),
      };
    }).toList();

    final pdfFile = await pdfService.generateBookingReceipt(
      patientName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      treatmentDate: _selectedDate != null
          ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
          : '',
      treatmentTime: _selectedHour != null && _selectedMinute != null
          ? () {
              // Extract hour and AM/PM from the selected hour (e.g., "10 AM" -> "10" and "AM")
              final parts = _selectedHour!.split(' ');
              final hour = parts[0];
              final amPm = parts.length > 1 ? parts[1] : '';
              return '$hour:$_selectedMinute $amPm';
            }()
          : '',
      branchName: _selectedBranch?.name ?? '',
      treatments: treatmentsList,
      payment: _selectedPayment ?? 'Cash',
      totalAmount: _totalAmountController.text,
      discountAmount: _discountController.text,
      advanceAmount: _advanceController.text,
      balanceAmount: _calculatedBalance.toStringAsFixed(0),
    );

    if (pdfFile != null && mounted) {
      // View PDF immediately
      await pdfService.viewPdf(pdfFile);

      // Navigate back to patient list
      if (mounted) {
        context.go(RouteNames.patientList);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: const CommonAppBar(
          showNotificationBadge: false,
        ),
        body: BlocConsumer<PatientRegistrationBloc, PatientRegistrationState>(
          listener: (context, state) {
            if (state is TreatmentsAndBranchesLoaded) {
              setState(() {
                _treatments = state.treatments;
                _branches = state.branches;
              });
            } else if (state is PatientRegistrationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );

              // Generate PDF directly
              _generateAndViewPdf();
            } else if (state is PatientRegistrationFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state is TreatmentsAndBranchesFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is PatientRegistrationLoading) {
              return const LoadingWidget(message: 'Loading...');
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Register',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.grey[300]),
                    const SizedBox(height: 24),

                    // Name Field
                    _buildLabel('Name'),
                    _buildTextField(
                      controller: _nameController,
                      hint: 'Enter your full name',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // WhatsApp Number Field
                    _buildLabel('WhatsApp number'),
                    _buildTextField(
                      controller: _phoneController,
                      hint: 'Enter your WhatsApp number',
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Address Field
                    _buildLabel('Address'),
                    _buildTextField(
                      controller: _addressController,
                      hint: 'Enter your full address',
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location Dropdown
                    _buildLabel('Location'),
                    _buildDropdown<String>(
                      value: _selectedLocation,
                      items: _locations,
                      hint: 'Select Location',
                      onChanged: (value) {
                        setState(() {
                          _selectedLocation = value!;
                        });
                      },
                      itemBuilder: (item) => item,
                    ),
                    const SizedBox(height: 16),

                    // Branch Dropdown
                    _buildLabel('Branch'),
                    _buildDropdown<Branch>(
                      value: _selectedBranch,
                      items: _branches,
                      hint: 'Select Branch',
                      onChanged: (value) {
                        setState(() {
                          _selectedBranch = value;
                        });
                      },
                      itemBuilder: (item) => item.name,
                    ),
                    const SizedBox(height: 16),

                    // Treatments Section
                    _buildLabel('Treatments'),
                    const SizedBox(height: 8),
                    _buildTreatmentsSection(),
                    const SizedBox(height: 16),

                    // Add Treatment Button
                    Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _showAddTreatmentDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            '+ Add Treatments',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Total Amount Field
                    _buildLabel('Total Amount'),
                    _buildTextField(
                      controller: _totalAmountController,
                      hint: 'Enter total amount',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter total amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Discount Field
                    _buildLabel('Discount'),
                    _buildTextField(
                      controller: _discountController,
                      hint: 'Enter discount',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Advance Amount Field
                    _buildLabel('Advance Amount'),
                    _buildTextField(
                      controller: _advanceController,
                      hint: 'Enter advance amount',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Balance Amount (Read-only)
                    _buildLabel('Balance Amount'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D9D9).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Text(
                        '₹${_calculatedBalance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Payment Option
                    _buildLabel('Payment Option'),
                    Row(
                      children: _paymentOptions.map((option) {
                        return Expanded(
                          child: Row(
                            children: [
                              Radio<String>(
                                value: option,
                                groupValue: _selectedPayment,
                                activeColor: const Color(0xFF006837),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPayment = value;
                                  });
                                },
                              ),
                              Text(
                                option,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Treatment Date
                    _buildLabel('Treatment Date'),
                    InkWell(
                      onTap: _showDatePicker,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9).withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDate == null
                                  ? 'Select Date'
                                  : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                              style: TextStyle(
                                color: _selectedDate == null
                                    ? Colors.black.withValues(alpha: 0.4)
                                    : Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            const Icon(Icons.calendar_today_outlined),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Treatment Time
                    _buildLabel('Treatment Time'),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown<String>(
                            value: _selectedHour,
                            items: _hours,
                            hint: 'Hour',
                            onChanged: (value) {
                              setState(() {
                                _selectedHour = value;
                              });
                            },
                            itemBuilder: (item) => item,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdown<String>(
                            value: _selectedMinute,
                            items: _minutes,
                            hint: 'Minutes',
                            onChanged: (value) {
                              setState(() {
                                _selectedMinute = value;
                              });
                            },
                            itemBuilder: (item) => item,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006837),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'SAVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.black.withValues(alpha: 0.4),
          fontSize: 16,
        ),
        filled: true,
        fillColor: const Color(0xFFD9D9D9).withValues(alpha: 0.25),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF006837),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required List<T> items,
    required String hint,
    required Function(T?) onChanged,
    required String Function(T) itemBuilder,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.black.withValues(alpha: 0.4),
          fontSize: 16,
        ),
        filled: true,
        fillColor: const Color(0xFFD9D9D9).withValues(alpha: 0.25),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(itemBuilder(item)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildTreatmentsSection() {
    if (_selectedTreatments.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'No treatments added yet',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: _selectedTreatments.entries.toList().asMap().entries.map((mapEntry) {
        final index = mapEntry.key;
        final entry = mapEntry.value;
        final treatment = _treatments.firstWhere((t) => t.id == entry.key);
        final maleCount = entry.value['male'] ?? 0;
        final femaleCount = entry.value['female'] ?? 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F1F1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                '${index + 1}.',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      treatment.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Male: ',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF006837),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '$maleCount',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Female: ',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF006837),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '$femaleCount',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFF006837), size: 20),
                    onPressed: () => _showEditTreatmentModal(entry.key, treatment),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red, size: 20),
                    onPressed: () {
                      setState(() {
                        _selectedTreatments.remove(entry.key);
                        _updateTotalAmount();
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showEditTreatmentModal(int treatmentId, Treatment treatment) {
    final maleCount = _selectedTreatments[treatmentId]?['male'] ?? 0;
    final femaleCount = _selectedTreatments[treatmentId]?['female'] ?? 0;
    int tempMale = maleCount;
    int tempFemale = femaleCount;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  Text(
                    treatment.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Male Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Male',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF006837),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF006837)),
                            onPressed: () {
                              setModalState(() {
                                if (tempMale > 0) tempMale--;
                              });
                            },
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF006837)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$tempMale',
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF006837)),
                            onPressed: () {
                              setModalState(() {
                                tempMale++;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Female Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Female',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF006837),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF006837)),
                            onPressed: () {
                              setModalState(() {
                                if (tempFemale > 0) tempFemale--;
                              });
                            },
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF006837)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$tempFemale',
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF006837)),
                            onPressed: () {
                              setModalState(() {
                                tempFemale++;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedTreatments[treatmentId] = {
                            'male': tempMale,
                            'female': tempFemale,
                          };
                          _updateTotalAmount();
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006837),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddTreatmentDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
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
                'Select Treatment',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _treatments.length,
                  itemBuilder: (context, index) {
                    final treatment = _treatments[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(treatment.name),
                      subtitle: Text('₹${treatment.price}'),
                      trailing: _selectedTreatments.containsKey(treatment.id)
                          ? const Icon(Icons.check, color: Color(0xFF006837))
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        if (_selectedTreatments.containsKey(treatment.id)) {
                          setState(() {
                            _selectedTreatments.remove(treatment.id);
                            _updateTotalAmount();
                          });
                        } else {
                          setState(() {
                            _selectedTreatments[treatment.id] = {'male': 0, 'female': 0};
                          });
                          // Show edit modal immediately after adding
                          _showEditTreatmentModal(treatment.id, treatment);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
