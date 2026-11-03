import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/hospital_service.dart';
import '../../services/doctor_service.dart';
import '../../services/emergency_service.dart';
import '../../models/emergency_model.dart';
import 'hospital_emergency_detail_screen.dart';

class CreateEmergencyScreen extends StatefulWidget {
  const CreateEmergencyScreen({super.key});

  @override
  State<CreateEmergencyScreen> createState() => _CreateEmergencyScreenState();
}

class _CreateEmergencyScreenState extends State<CreateEmergencyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _priority = "MEDIUM";
  String? _selectedDoctorId;
  List<dynamic> _doctors = [];

  bool _loading = false;
  bool _loadingDoctors = true;
  final HospitalService _hospitalService = HospitalService();
  final DoctorService _doctorService = DoctorService();

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    try {
      final doctors = await _doctorService.getDoctors();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _loadingDoctors = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDoctorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a verifying doctor.")));
      return;
    }
    
    setState(() => _loading = true);

    try {
      // Create Case (Application Part Only)
      final String caseId = await _hospitalService.createEmergencyRequest(
        patientName: _patientNameController.text.trim(),
        disease: _diseaseController.text.trim(),
        description: _descriptionController.text.trim(),
        amountNeeded: double.parse(_amountController.text.trim()),
        priority: _priority,
        doctorId: _selectedDoctorId,
      );

      // Fetch the full model for the new case
      final emergencyData = await EmergencyService().getEmergencyDetails(caseId);
      final emergency = EmergencyModel.fromJson(emergencyData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Emergency Case Added Successfully"), backgroundColor: AppColors.success),
      );

      // Navigate to Details instead of just popping
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HospitalEmergencyDetailScreen(emergency: emergency))
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Submission Error: ${e.toString()}"), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("New Emergency", style: AppTextStyles.h3),
      ),
      body: _loadingDoctors 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildSectionTitle("Assign Verifying Doctor"),
              _buildDoctorDropdown(),
              const SizedBox(height: 24),
              _buildSectionTitle("Patient Details"),
              _buildField("Patient Full Name", _patientNameController, Icons.person_outline_rounded),
              _buildField("Diagnosis / Condition", _diseaseController, Icons.medical_services_outlined),
              _buildField("Funding Goal (₹)", _amountController, Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
              _buildField("Medical Summary", _descriptionController, Icons.description_outlined, maxLines: 3),
              
              const SizedBox(height: 24),
              _buildSectionTitle("Priority Level"),
              _buildPrioritySelector(),

              const SizedBox(height: 48),
              _buildSubmitButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("New Case", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text("Submit a new funding application. You can upload medical documents for verification review later.", 
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
      ],
    ).animate().fadeIn();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(title, style: AppTextStyles.label.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDoctorDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedDoctorId,
          isExpanded: true,
          hint: const Text("Select Doctor"),
          items: _doctors.map((d) => DropdownMenuItem<String>(
            value: d['id'].toString(),
            child: Text("${d['doctor_name']} (${d['department']})"),
          )).toList(),
          onChanged: (val) => setState(() => _selectedDoctorId = val),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primaryGold, size: 20),
        ),
        validator: (val) => val!.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ["LOW", "MEDIUM", "HIGH", "CRITICAL"].map((p) {
        bool selected = _priority == p;
        return GestureDetector(
          onTap: () => setState(() => _priority = p),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryGold : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? AppColors.primaryGold : Colors.black12),
            ),
            child: Text(p, style: TextStyle(
              fontSize: 10, 
              fontWeight: FontWeight.bold, 
              color: selected ? Colors.white : AppColors.textSecondary
            )),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _loading ? null : _submitRequest,
        child: _loading 
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                SizedBox(width: 16),
                Text("Creating Case..."),
              ],
            )
          : Text("Add Emergency Case", style: AppTextStyles.button),
      ),
    );
  }
}
