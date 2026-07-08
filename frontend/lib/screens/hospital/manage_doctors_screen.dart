import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/doctor_service.dart';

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
    File? signatureFile;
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
              color: const Color(0xFFF3F1E8), // Match the cream background in screenshot
              borderRadius: BorderRadius.circular(32),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Register Doctor", style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 24),
                  _buildDialogField("Doctor Name", nameController),
                  const SizedBox(height: 16),
                  _buildDialogField("Registration Number", regController),
                  const SizedBox(height: 16),
                  _buildDialogField("Department", deptController),
                  const SizedBox(height: 24),
                  signatureFile == null
                      ? GestureDetector(
                          onTap: () async {
                            FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
                            if (result != null) {
                              setDialogState(() => signatureFile = File(result.files.single.path!));
                            }
                          },
                          child: Container(
                            height: 120,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.upload_file_rounded, color: AppColors.primaryGold, size: 32),
                                SizedBox(height: 8),
                                Text("Upload Signature", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(signatureFile!, height: 100, fit: BoxFit.cover),
                            ),
                            TextButton(
                              onPressed: () => setDialogState(() => signatureFile = null),
                              child: const Text("Remove", style: TextStyle(color: AppColors.primaryGold)),
                            ),
                          ],
                        ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: registering ? null : () => Navigator.pop(context),
                        child: const Text("Cancel", style: TextStyle(color: AppColors.primaryGold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: registering 
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Register", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Doctor Management", style: AppTextStyles.h3)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _doctors.isEmpty
              ? const Center(child: Text("No doctors registered yet."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = _doctors[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: AppColors.primaryGold),
                        ),
                        title: Text(doctor['doctor_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${doctor['department']} | ${doctor['registration_number']}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await _doctorService.deleteDoctor(doctor['id']);
                            _fetchDoctors();
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDoctorDialog,
        backgroundColor: AppColors.primaryGold,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
