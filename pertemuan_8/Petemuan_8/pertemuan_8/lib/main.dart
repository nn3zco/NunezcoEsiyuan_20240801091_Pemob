import 'package:flutter/material.dart';
import 'screens/user_list_view.dart';
import 'screens/admin_list_view.dart';
import 'screens/api_tester_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum Mobile - User & Admin API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _showNimInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.school, color: Colors.indigo),
            SizedBox(width: 10),
            Text('Ketentuan Angka NIM'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Perhitungan Variabel N & ID:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• NIM: 20240801091'),
            Text('• 3 Digit Terakhir NIM: 091'),
            Text('• Digit: 0, 9, 1 -> Angka tengah (9) digeser ke belakang'),
            Text('• Variabel N = 19 (dari 019)'),
            Divider(height: 20),
            Text(
              'Rumus ID Tugas:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text('• ID User (1499 + N): 1499 + 19 = 1518'),
            Text('  (atau 1499 + 91 = 1590 jika tanpa geser)'),
            SizedBox(height: 4),
            Text('• ID Admin (792 + N): 792 + 19 = 811'),
            Text('  (atau 792 + 91 = 883 jika tanpa geser)'),
            Divider(height: 20),
            Text(
              'Kedua ID telah terintegrasi di dalam aplikasi untuk pengujian CRUD User dan Admin.',
              style: TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      UserListView(
        onOpenTester: () {
          setState(() {
            _currentIndex = 2; // Pindah ke tab tester
          });
        },
      ),
      const AdminListView(),
      const ApiTesterScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Praktikum 8: User & Admin API',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'NIM: 20240801091 | ID User: 1518 | ID Admin: 811',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Informasi Ketentuan NIM',
            icon: const Icon(Icons.info_outline),
            onPressed: _showNimInfoDialog,
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Daftar User',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings),
            label: 'Daftar Admin',
          ),
          NavigationDestination(
            icon: Icon(Icons.code_outlined),
            selectedIcon: Icon(Icons.code),
            label: 'CRUD Tester',
          ),
        ],
      ),
    );
  }
}
