import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/hospital_service.dart';
import '../../services/doctor_service.dart';
import '../../models/emergency_model.dart';

class EditEmergencyScreen extends StatefulWidget {
  final EmergencyModel emergency;
  const EditEmergencyScreen({super.key, required this.emergency});

  @override
  State<EditEmergencyScreen> createState() => _EditEmergencyScreenState();
}

class _EditEmergencyScreenState extends State<EditEmergencyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _patientNameController;
  late TextEditingController _diseaseController;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  
  late String _priority;
  String? _selectedDoctorId;
  List<dynamic> _doctors = [];

  bool _loading = false;
  bool _loadingDoctors = true;
  final HospitalService _hospitalService = HospitalService();
  final DoctorService _doctorService = DoctorService();

  @override
  void initState() {
    super.initState();
    _patientNameController = TextEditingController(text: widget.emergency.patientName);
    _diseaseController = TextEditingController(text: widget.emergency.disease);
    _amountController = TextEditingController(text: widget.emergency.amountNeeded.toInt().toString());
    _descriptionController = TextEditingController(text: widget.emergency.description);
    _priority = widget.emergency.priority;
    
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    try {
      final doctors = await _doctorService.getDoctors();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          // Pre-select doctor if match found
          for (var doc in doctors) {
            if (doc['doctor_name'] == widget.emergency.doctorName) {
              _selectedDoctorId = doc['id'].toString();
              break;
            }
          }
          _loadingDoctors = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  Future<void> _updateRequest() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);

    try {
      await _hospitalService.updateEmergencyRequest(
        id: widget.emergency.id,
        patientName: _patientNameController.text.trim(),
        disease: _diseaseController.text.trim(),
        description: _descriptionController.text.trim(),
        amountNeeded: double.parse(_amountController.text.trim()),
        priority: _priority,
        doctorId: _selectedDoctorId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Case Updated Successfully"), backgroundColor: AppColors.success),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Update Error: ${e.toString()}"), backgroundColor: AppColors.danger),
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
        title: Text("Edit Case", style: AppTextStyles.h3),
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
        Text("Modify Details", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text("Update the medical condition or funding requirements for this case.", 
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
        onPressed: _loading ? null : _updateRequest,
        child: _loading 
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                SizedBox(width: 16),
                Text("Updating Case..."),
              ],
            )
          : Text("Save Changes", style: AppTextStyles.button),
      ),
    );
  }
}
