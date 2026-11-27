import 'package:flutter/material.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';

class AdminListView extends StatefulWidget {
  const AdminListView({super.key});

  @override
  State<AdminListView> createState() => _AdminListViewState();
}

class _AdminListViewState extends State<AdminListView> {
  late Future<List<Admin>> _futureAdmins;
  final TextEditingController _searchIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshAdmins();
  }

  @override
  void dispose() {
    _searchIdController.dispose();
    super.dispose();
  }

  void _refreshAdmins() {
    setState(() {
      _futureAdmins = AdminService.getAdmins();
    });
  }

  // Method untuk menghapus data Admin berdasarkan ID
  Future<void> _deleteAdmin(Admin admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Admin?'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus Admin:\n\n'
          '• ID: ${admin.id}\n'
          '• Nama: ${admin.name}\n'
          '• Dept: ${admin.department}\n\n'
          'Operasi ini memanggil AdminService.deleteAdmin(${admin.id}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminService.deleteAdmin(admin.id);
      _refreshAdmins();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: success ? Colors.green.shade800 : Colors.red.shade800,
            content: Text(
              success
                  ? 'Berhasil menghapus Admin ID: ${admin.id} (${admin.name})'
                  : 'Gagal menghapus Admin ID: ${admin.id}',
            ),
          ),
        );
      }
    }
  }

  // Method untuk mengambil satu data Admin berdasarkan ID (getAdmin(id))
  Future<void> _fetchDetailAdminById(int id) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final admin = await AdminService.getAdmin(id);
      if (mounted) {
        Navigator.pop(context); // Tutup loading dialog
        _showAdminDetailDialog(admin);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Tutup loading dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Admin Tidak Ditemukan'),
            content: Text('Error: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    }
  }

  // Dialog untuk menampilkan detail Admin
  void _showAdminDetailDialog(Admin admin) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.indigo.shade100,
              child: const Icon(Icons.shield, color: Colors.indigo),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Detail Admin',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.numbers, 'ID Admin', admin.id.toString(), isHighlight: admin.id == 811),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.person, 'Nama', admin.name),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.email, 'Email', admin.email),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.business, 'Department', admin.department),
            if (admin.id == 811 || admin.id == 883) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade400),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.stars, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ID ini sesuai dengan rumus ID Admin NIM: 792 + N',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteAdmin(admin);
            },
            icon: const Icon(Icons.delete, size: 18),
            label: const Text('Hapus Admin'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool isHighlight = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: isHighlight ? Colors.amber.shade900 : Colors.indigo),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: isHighlight ? Colors.amber.shade900 : Colors.black87,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Banner Info Formula NIM
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.indigo.shade50,
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.indigo),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Ketentuan ID Admin: 792 + N',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                      ),
                      Text(
                        'NIM: 20240801091 | 3 Digit: 091 | N = 19 | ID Admin = 811',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Reset Data Admin',
                  icon: const Icon(Icons.restore, color: Colors.indigo),
                  onPressed: () async {
                    await AdminService.resetToDefault();
                    _refreshAdmins();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Daftar Admin di-reset ke data default')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          // Input Cari Admin berdasarkan ID (getAdmin(id))
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchIdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cari Admin berdasarkan ID (getAdmin(id))',
                      hintText: 'Contoh: 811',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onPressed: () {
                    final id = int.tryParse(_searchIdController.text.trim());
                    if (id != null) {
                      _fetchDetailAdminById(id);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Masukkan ID Admin angka yang valid')),
                      );
                    }
                  },
                  child: const Text('Cari'),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: () {
                    _searchIdController.text = '811';
                    _fetchDetailAdminById(811);
                  },
                  child: const Text('ID NIM: 811'),
                ),
              ],
            ),
          ),

          // List Admin
          Expanded(
            child: FutureBuilder<List<Admin>>(
              future: _futureAdmins,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 8),
                        Text('Gagal memuat Admin: ${snapshot.error}'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _refreshAdmins,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final admins = snapshot.data ?? [];

                if (admins.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.admin_panel_settings_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'Semua Admin telah dihapus.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await AdminService.resetToDefault();
                            _refreshAdmins();
                          },
                          icon: const Icon(Icons.restore),
                          label: const Text('Kembalikan Data Admin Awal'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _refreshAdmins(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: admins.length,
                    itemBuilder: (context, index) {
                      final admin = admins[index];
                      final isNimAdmin = admin.id == 811 || admin.id == 883;

                      return Card(
                        elevation: isNimAdmin ? 3 : 1,
                        color: isNimAdmin ? Colors.amber.shade50 : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isNimAdmin ? Colors.amber.shade400 : Colors.grey.shade200,
                            width: isNimAdmin ? 2 : 1,
                          ),
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: isNimAdmin ? Colors.amber.shade600 : Colors.indigo.shade100,
                            foregroundColor: isNimAdmin ? Colors.white : Colors.indigo.shade900,
                            child: Text(
                              admin.name.isNotEmpty ? admin.name[0] : 'A',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  admin.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              if (isNimAdmin)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade700,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'NIM ADMIN',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.email_outlined, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(admin.email, style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Dept: ${admin.department}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.indigo.shade800,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'ID: ${admin.id}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isNimAdmin ? Colors.amber.shade900 : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Tombol Hapus Admin berdasarkan ID
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: 'Hapus Admin (ID: ${admin.id})',
                                onPressed: () => _deleteAdmin(admin),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                          onTap: () => _showAdminDetailDialog(admin),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
