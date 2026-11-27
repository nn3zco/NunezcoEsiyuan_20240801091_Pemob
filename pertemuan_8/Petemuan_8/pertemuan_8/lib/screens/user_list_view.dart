import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserListView extends StatefulWidget {
  final VoidCallback onOpenTester;

  const UserListView({super.key, required this.onOpenTester});

  @override
  State<UserListView> createState() => _UserListViewState();
}

class _UserListViewState extends State<UserListView> {
  late Future<List<User>> _futureUsers;
  final TextEditingController _searchIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshUsers();
  }

  @override
  void dispose() {
    _searchIdController.dispose();
    super.dispose();
  }

  void _refreshUsers() {
    setState(() {
      _futureUsers = ApiService.getUsers();
    });
  }

  // Method untuk menghapus User berdasarkan ID
  Future<void> _deleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengguna?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus Pengguna:\n\n'
          '• ID: ${user.id}\n'
          '• Nama: ${user.name}\n'
          '• Email: ${user.email}\n',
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
      final success = await ApiService.deleteUser(user.id);
      _refreshUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Berhasil menghapus User ID: ${user.id}'
                  : 'Gagal menghapus User ID: ${user.id}',
            ),
          ),
        );
      }
    }
  }

  // Method untuk mengambil satu data User berdasarkan ID (GET)
  Future<void> _fetchDetailUserById(int id) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = await ApiService.getUser(id);
      if (mounted) {
        Navigator.pop(context);
        _showUserDetailDialog(user);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Pengguna Tidak Ditemukan'),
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

  // Dialog detail User
  void _showUserDetailDialog(User user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.person, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Detail Pengguna',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.numbers, 'ID User', user.id.toString(), isHighlight: user.id == 1518),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.person, 'Nama', user.name),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.email, 'Email', user.email),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.location_city, 'Kota', user.city),
            if (user.id == 1518 || user.id == 1590) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.stars, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ID ini adalah ID User NIM: 1499 + N',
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
              _deleteUser(user);
            },
            icon: const Icon(Icons.delete, size: 18),
            label: const Text('Hapus User'),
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
        Icon(icon, size: 20, color: isHighlight ? Colors.blue.shade900 : Colors.blue),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: isHighlight ? Colors.blue.shade900 : Colors.black87,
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
          // Banner Info Formula NIM User
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Ketentuan ID User: 1499 + N',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      Text(
                        'NIM: 20240801091 | 3 Digit: 091 | N = 19 | ID User = 1518',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Reset Data User ke Default',
                  icon: const Icon(Icons.restore, color: Colors.blue),
                  onPressed: () async {
                    await ApiService.resetToDefault();
                    _refreshUsers();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Daftar User di-reset ke data default')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          // Input Cari User berdasarkan ID (GET)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchIdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cari User berdasarkan ID (getUser(id))',
                      hintText: 'Contoh: 1 atau 1518',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onPressed: () {
                    final id = int.tryParse(_searchIdController.text.trim());
                    if (id != null) {
                      _fetchDetailUserById(id);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Masukkan ID User yang valid')),
                      );
                    }
                  },
                  child: const Text('Cari'),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: () {
                    _searchIdController.text = '1518';
                    _fetchDetailUserById(1518);
                  },
                  child: const Text('ID NIM: 1518'),
                ),
              ],
            ),
          ),

          // List User
          Expanded(
            child: FutureBuilder<List<User>>(
              future: _futureUsers,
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
                        Text('Gagal memuat User: ${snapshot.error}'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _refreshUsers,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final users = snapshot.data ?? [];

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('Tidak ada data pengguna.'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await ApiService.resetToDefault();
                            _refreshUsers();
                          },
                          icon: const Icon(Icons.restore),
                          label: const Text('Kembalikan Data Awal'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _refreshUsers(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      final isNimUser = user.id == 1518 || user.id == 1590;

                      return Card(
                        elevation: isNimUser ? 3 : 1,
                        color: isNimUser ? Colors.blue.shade50 : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isNimUser ? Colors.blue.shade400 : Colors.grey.shade200,
                            width: isNimUser ? 2 : 1,
                          ),
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: isNimUser ? Colors.blue.shade700 : Colors.blue.shade100,
                            foregroundColor: isNimUser ? Colors.white : Colors.blue.shade900,
                            child: Text(
                              user.name.isNotEmpty ? user.name[0] : 'U',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  user.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              if (isNimUser)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade700,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'NIM USER',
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
                                  Text(user.email, style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text('Kota: ${user.city}', style: const TextStyle(fontSize: 12)),
                                  const SizedBox(width: 12),
                                  Text(
                                    'ID: ${user.id}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isNimUser ? Colors.blue.shade900 : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: 'Hapus User (ID: ${user.id})',
                                onPressed: () => _deleteUser(user),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                          onTap: () => _showUserDetailDialog(user),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onOpenTester,
        icon: const Icon(Icons.tune),
        label: const Text('Tester CRUD API'),
      ),
    );
  }
}
