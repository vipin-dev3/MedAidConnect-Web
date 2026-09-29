import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/doctor_service.dart';
import '../admin/doctor_detail_screen.dart';

class ManageDoctorsScreen extends StatefulWidget {
  const ManageDoctorsScreen({super.key});

  @override
  State<ManageDoctorsScreen> createState() => _ManageDoctorsScreenState();
}

class _ManageDoctorsScreenState extends State<ManageDoctorsScreen> {
  final DoctorService _doctorService = DoctorService();
  List<dynamic> _doctors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    try {
      final doctors = await _doctorService.getDoctors();
      setState(() { _doctors = doctors; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _showAddDoctorDialog() {
    final nameController = TextEditingController();
    final regController = TextEditingController();
    final deptController = TextEditingController();
    PlatformFile? signatureFile;
    bool registering = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white, // Changed to clean white for professional look
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                  ),
                  const SizedBox(height: 24),
                  Text("Register Doctor", style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Text("Add professional details and signature", style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 32),
                  _buildDialogField("Doctor Name", "Dr. Arjun Patel", nameController, Icons.person_outline_rounded),
                  const SizedBox(height: 20),
                  _buildDialogField("Registration Number", "REG12345", regController, Icons.badge_outlined),
                  const SizedBox(height: 20),
                  _buildDialogField("Department", "General Surgery", deptController, Icons.business_center_outlined),
                  const SizedBox(height: 28),
                  signatureFile == null
                      ? GestureDetector(
                          onTap: () async {
                            FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                            if (result != null) {
                              setDialogState(() => signatureFile = result.files.single);
                            }
                          },
                          child: Container(
                            height: 140,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primaryGold.withOpacity(0.2), style: BorderStyle.solid),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
                                  child: const Icon(Icons.draw_rounded, color: AppColors.primaryGold, size: 28),
                                ),
                                const SizedBox(height: 12),
                                Text("Upload Digital Signature", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.primaryGold)),
                                const SizedBox(height: 4),
                                Text("JPG, PNG up to 5MB", style: AppTextStyles.bodySm.copyWith(color: Colors.grey)),
                              ],
                            ),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.black.withOpacity(0.05)),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(19),
                                child: signatureFile!.bytes != null
                                    ? Image.memory(signatureFile!.bytes!, height: 120, width: double.infinity, fit: BoxFit.contain)
                                    : const SizedBox(height: 120),
                              ),
                              TextButton.icon(
                                onPressed: () => setDialogState(() => signatureFile = null),
                                icon: const Icon(Icons.refresh_rounded, size: 16),
                                label: const Text("Replace Signature"),
                                style: TextButton.styleFrom(foregroundColor: AppColors.primaryGold),
                              ),
                            ],
                          ),
                        ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: registering ? null : () async {
                        if (nameController.text.trim().isEmpty || 
                            regController.text.trim().isEmpty || 
                            deptController.text.trim().isEmpty || 
                            signatureFile == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please fill all fields and upload signature")),
                          );
                          return;
                        }

                        setDialogState(() => registering = true);
                        try {
                          await _doctorService.registerDoctor(
                            name: nameController.text.trim(),
                            regNo: regController.text.trim(),
                            department: deptController.text.trim(),
                            signature: signatureFile!,
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                            _fetchDoctors();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Doctor registered successfully"), backgroundColor: AppColors.success),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            setDialogState(() => registering = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Registration Failed: ${e.toString().replaceAll("Exception: ", "")}"), backgroundColor: AppColors.danger),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: registering 
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Register Doctor", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: registering ? null : () => Navigator.pop(context),
                    child: Text("Cancel", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, String hint, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ),
        TextField(
          controller: controller,
          style: AppTextStyles.bodyMd,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, size: 20, color: AppColors.primaryGold.withOpacity(0.6)),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withOpacity(0.05))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primaryGold, width: 1)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Doctor Management", style: AppTextStyles.h3),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _doctors.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = _doctors[index];
                    return _buildDoctorCard(doctor, index);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDoctorDialog,
        backgroundColor: AppColors.primaryGold,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 64, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text("No doctors registered yet", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(dynamic doctor, int index) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doctor))),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.04)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.primaryGold, size: 24),
          ),
          title: Text(
            doctor['doctor_name'],
            style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold, letterSpacing: -0.2),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              "${doctor['department']} | ${doctor['registration_number']}",
              style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
            ),
          ),
          trailing: Container(
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
              onPressed: () => _confirmDelete(doctor),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveY(begin: 10, end: 0);
  }

  void _confirmDelete(dynamic doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Delete Doctor?"),
        content: Text("Are you sure you want to remove Dr. ${doctor['doctor_name']}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _doctorService.deleteDoctor(doctor['id']);
              _fetchDoctors();
            },
            child: const Text("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
