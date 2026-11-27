import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/admin.dart';
import '../services/api_service.dart';
import '../services/admin_service.dart';

class ApiTesterScreen extends StatefulWidget {
  final int? initialId;
  final String initialEntity; // 'User' atau 'Admin'

  const ApiTesterScreen({
    super.key,
    this.initialId,
    this.initialEntity = 'User',
  });

  @override
  State<ApiTesterScreen> createState() => _ApiTesterScreenState();
}

class _ApiTesterScreenState extends State<ApiTesterScreen> {
  late String selectedEntity; // 'User' atau 'Admin'
  String selectedMethod = 'GET';

  final TextEditingController idController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController extraController = TextEditingController(); // City untuk User, Department untuk Admin

  bool isLoading = false;
  dynamic result;
  String? errorMessage;
  String? requestSummary;

  @override
  void initState() {
    super.initState();
    selectedEntity = widget.initialEntity;
    if (widget.initialId != null) {
      idController.text = widget.initialId.toString();
    } else {
      // Default id sesuai entitas
      idController.text = selectedEntity == 'User' ? '1518' : '811';
    }
    _fillDefaultForm();
  }

  void _fillDefaultForm() {
    if (selectedEntity == 'User') {
      nameController.text = 'Nunezco Esiyuan';
      emailController.text = 'nunezco@student.esaunggul.ac.id';
      extraController.text = 'Jakarta';
    } else {
      nameController.text = 'Nunezco Esiyuan';
      emailController.text = 'nunezco.admin@esaunggul.ac.id';
      extraController.text = 'Mobile Application & Security';
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    extraController.dispose();
    super.dispose();
  }

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text.trim());

    // Validasi ID untuk method yang membutuhkan ID
    if (selectedMethod != 'POST' && id == null) {
      _showSnackbar('Silakan masukkan ID angka yang valid');
      return;
    }

    // Validasi Nama
    if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
        nameController.text.trim().isEmpty) {
      _showSnackbar('Nama tidak boleh kosong');
      return;
    }

    // Validasi Email
    if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
        emailController.text.trim().isEmpty) {
      _showSnackbar('Email tidak boleh kosong');
      return;
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
      requestSummary = null;
    });

    try {
      dynamic response;
      String summary = '';

      if (selectedEntity == 'User') {
        // OPERASI USER
        switch (selectedMethod) {
          case 'GET':
            summary = 'GET /users/$id (Mengambil data User ID: $id)';
            final user = await ApiService.getUser(id!);
            response = user.toJson();
            break;

          case 'POST':
            final targetId = id ?? 1518; // Default 1499 + N = 1518
            summary = 'POST /users (Menambahkan User baru ID NIM: $targetId)';
            final user = await ApiService.createUser(
              nameController.text.trim(),
              emailController.text.trim(),
              city: extraController.text.trim().isNotEmpty ? extraController.text.trim() : 'Jakarta',
              customId: targetId,
            );
            response = user.toJson();
            break;

          case 'PUT':
            summary = 'PUT /users/$id (Memperbarui nama dan email User)';
            final user = await ApiService.updateUser(
              id!,
              nameController.text.trim(),
              emailController.text.trim(),
              city: extraController.text.trim().isNotEmpty ? extraController.text.trim() : 'Jakarta',
            );
            response = user.toJson();
            break;

          case 'PATCH':
            summary = 'PATCH /users/$id (Memperbarui nama dengan "- Flutter Developer")';
            final user = await ApiService.patchUser(
              id!,
              nameController.text.trim(),
            );
            response = user.toJson();
            break;

          case 'DELETE':
            summary = 'DELETE /users/$id (Menghapus User ID: $id)';
            final success = await ApiService.deleteUser(id!);
            response = {
              'success': success,
              'message': success
                  ? 'User dengan ID $id berhasil dihapus.'
                  : 'Gagal menghapus user.',
            };
            break;
        }
      } else {
        // OPERASI ADMIN
        switch (selectedMethod) {
          case 'GET':
            summary = 'GET /admins/$id (Mengambil data Admin ID: $id)';
            final admin = await AdminService.getAdmin(id!);
            response = admin.toJson();
            break;

          case 'POST':
            final targetId = id ?? 811;
            summary = 'POST /admins (Menambahkan Admin baru ID: $targetId)';
            final admin = Admin(
              id: targetId,
              name: nameController.text.trim(),
              email: emailController.text.trim(),
              department: extraController.text.trim().isNotEmpty ? extraController.text.trim() : 'IT Security',
            );
            await AdminService.createAdmin(admin);
            response = admin.toJson();
            break;

          case 'DELETE':
            summary = 'DELETE /admins/$id (Menghapus data Admin ID: $id)';
            final success = await AdminService.deleteAdmin(id!);
            response = {
              'success': success,
              'deleted_id': id,
              'message': success
                  ? 'Admin dengan ID $id berhasil dihapus dari sistem.'
                  : 'Gagal menghapus: Admin dengan ID $id tidak ditemukan.',
            };
            break;

          default:
            throw Exception('Method $selectedMethod tidak didukung untuk Admin');
        }
      }

      setState(() {
        requestSummary = summary;
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showSnackbar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final isUser = selectedEntity == 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Method Tester (CRUD)'),
        backgroundColor: isUser ? Colors.blue : Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pilihan Entitas: User vs Admin
            const Text('Pilih Entitas Target:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Model User')),
                    selected: selectedEntity == 'User',
                    selectedColor: Colors.blue.shade100,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          selectedEntity = 'User';
                          selectedMethod = 'GET';
                          idController.text = '1518';
                          _fillDefaultForm();
                          result = null;
                          errorMessage = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Model Admin')),
                    selected: selectedEntity == 'Admin',
                    selectedColor: Colors.indigo.shade100,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          selectedEntity = 'Admin';
                          selectedMethod = 'GET';
                          idController.text = '811';
                          _fillDefaultForm();
                          result = null;
                          errorMessage = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Dropdown HTTP Method
            const Text('HTTP Method:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.http),
              ),
              items: [
                const DropdownMenuItem(value: 'GET', child: Text('GET - Mengambil Data')),
                if (isUser) ...[
                  const DropdownMenuItem(value: 'POST', child: Text('POST - Menambahkan Data Baru')),
                  const DropdownMenuItem(value: 'PUT', child: Text('PUT - Memperbarui Nama & Email')),
                  const DropdownMenuItem(value: 'PATCH', child: Text('PATCH - Perbarui Nama + "- Flutter Developer"')),
                  const DropdownMenuItem(value: 'DELETE', child: Text('DELETE - Menghapus Data User')),
                ] else ...[
                  const DropdownMenuItem(value: 'POST', child: Text('POST - Menambahkan Admin Baru')),
                  const DropdownMenuItem(value: 'DELETE', child: Text('DELETE - Menghapus Admin (deleteAdmin(id))')),
                ],
              ],
              onChanged: (val) {
                setState(() {
                  selectedMethod = val!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),

            const SizedBox(height: 16),

            // Shortcut ID NIM Button
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.flash_on, size: 16),
                  label: const Text('ID NIM User: 1518 (1499 + N)'),
                  onPressed: () {
                    setState(() {
                      selectedEntity = 'User';
                      idController.text = '1518';
                    });
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.flash_on, size: 16),
                  label: const Text('ID NIM Admin: 811 (792 + N)'),
                  onPressed: () {
                    setState(() {
                      selectedEntity = 'Admin';
                      idController.text = '811';
                    });
                  },
                ),
                if (selectedMethod == 'PATCH')
                  ActionChip(
                    avatar: const Icon(Icons.edit, size: 16),
                    label: const Text('Append "- Flutter Developer"'),
                    onPressed: () {
                      if (!nameController.text.contains('- Flutter Developer')) {
                        nameController.text = '${nameController.text.trim()} - Flutter Developer';
                      }
                    },
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Input Fields
            TextField(
              controller: idController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isUser ? 'User ID (1499 + N = 1518)' : 'Admin ID (792 + N = 811)',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),

            if (selectedMethod != 'GET' && selectedMethod != 'DELETE') ...[
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ],

            if (selectedMethod == 'POST' || selectedMethod == 'PUT') ...[
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: extraController,
                decoration: InputDecoration(
                  labelText: isUser ? 'City' : 'Department',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(isUser ? Icons.location_city : Icons.business),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Tombol Kirim Request
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUser ? Colors.blue : Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(isLoading ? 'Mengirim Request...' : 'Kirim Request ($selectedMethod)'),
              ),
            ),

            const SizedBox(height: 24),

            // Output Hasil Response
            if (result != null || errorMessage != null) ...[
              Text(
                'Response Result: ${requestSummary ?? ''}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: errorMessage != null ? Colors.red.shade50 : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red.shade400 : Colors.green.shade600,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? 'Error:\n$errorMessage'
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: errorMessage != null ? Colors.red.shade900 : Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
