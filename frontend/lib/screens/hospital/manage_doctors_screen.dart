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

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text("Register Doctor", style: AppTextStyles.h3),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Doctor Name")),
                TextField(controller: regController, decoration: const InputDecoration(labelText: "Registration Number")),
                TextField(controller: deptController, decoration: const InputDecoration(labelText: "Department")),
                const SizedBox(height: 20),
                signatureFile == null
                    ? ElevatedButton.icon(
                        onPressed: () async {
                          FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
                          if (result != null) {
                            setDialogState(() => signatureFile = File(result.files.single.path!));
                          }
                        },
                        icon: const Icon(Icons.upload),
                        label: const Text("Upload Signature"),
                      )
                    : Column(
                        children: [
                          Image.file(signatureFile!, height: 100),
                          TextButton(
                            onPressed: () => setDialogState(() => signatureFile = null),
                            child: const Text("Remove"),
                          ),
                        ],
                      ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty && signatureFile != null) {
                  await _doctorService.registerDoctor(
                    name: nameController.text,
                    regNo: regController.text,
                    department: deptController.text,
                    signature: signatureFile!,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    _fetchDoctors();
                  }
                }
              },
              child: const Text("Register"),
            ),
          ],
        ),
      ),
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
