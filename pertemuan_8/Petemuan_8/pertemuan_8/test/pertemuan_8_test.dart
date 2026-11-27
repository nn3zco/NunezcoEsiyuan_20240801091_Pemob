import 'package:flutter_test/flutter_test.dart';
import 'package:pertemuan_8/models/admin.dart';
import 'package:pertemuan_8/models/user.dart';
import 'package:pertemuan_8/services/admin_service.dart';
import 'package:pertemuan_8/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Pengujian Model dan Ketentuan NIM 20240801091', () {
    test('Kalkulasi Rumus NIM Mahasiswa', () {
      const nim = '20240801091';
      final lastThreeDigits = nim.substring(nim.length - 3); // '091'
      expect(lastThreeDigits, '091');

      // Angka tengah (9) digeser ke belakang -> 019 = 19
      const n = 19;
      const idUser = 1499 + n; // 1518
      const idAdmin = 792 + n; // 811

      expect(idUser, 1518);
      expect(idAdmin, 811);
    });

    test('Implementasi Admin.fromJson() dan toJson()', () {
      final jsonMap = {
        'id': 811,
        'name': 'Nunezco Esiyuan',
        'email': 'nunezco.admin@esaunggul.ac.id',
        'department': 'Mobile Development & System Security',
      };

      final admin = Admin.fromJson(jsonMap);

      expect(admin.id, 811);
      expect(admin.name, 'Nunezco Esiyuan');
      expect(admin.email, 'nunezco.admin@esaunggul.ac.id');
      expect(admin.department, 'Mobile Development & System Security');

      final serialized = admin.toJson();
      expect(serialized['id'], 811);
      expect(serialized['department'], 'Mobile Development & System Security');
    });

    test('Implementasi User.fromJson() dan toJson()', () {
      final jsonMap = {
        'id': 1518,
        'name': 'Nunezco Esiyuan',
        'email': 'nunezco@student.esaunggul.ac.id',
        'address': {
          'city': 'Jakarta',
        },
      };

      final user = User.fromJson(jsonMap);

      expect(user.id, 1518);
      expect(user.name, 'Nunezco Esiyuan');
      expect(user.email, 'nunezco@student.esaunggul.ac.id');
      expect(user.city, 'Jakarta');
    });
  });

  group('Pengujian AdminService', () {
    test('getAdmins() mengambil seluruh data admin', () async {
      final admins = await AdminService.getAdmins();
      expect(admins.isNotEmpty, true);
      // Memastikan ada admin dengan ID NIM 811
      expect(admins.any((a) => a.id == 811), true);
    });

    test('getAdmin(id) mengambil detail Admin berdasarkan ID NIM', () async {
      final admin = await AdminService.getAdmin(811);
      expect(admin.id, 811);
      expect(admin.name, contains('Nunezco'));
    });

    test('deleteAdmin(id) menghapus data Admin berdasarkan ID', () async {
      final initialAdmins = await AdminService.getAdmins();
      expect(initialAdmins.any((a) => a.id == 811), true);

      final deleteSuccess = await AdminService.deleteAdmin(811);
      expect(deleteSuccess, true);

      final afterDeleteAdmins = await AdminService.getAdmins();
      expect(afterDeleteAdmins.any((a) => a.id == 811), false);
    });
  });

  group('Pengujian ApiService (CRUD User)', () {
    test('getUsers() & getUser(id)', () async {
      final users = await ApiService.getUsers();
      expect(users.isNotEmpty, true);

      final user = await ApiService.getUser(1518);
      expect(user.id, 1518);
    });

    test('PATCH menambahkan "- Flutter Developer"', () async {
      final updated = await ApiService.patchUser(1518, 'Nunezco Esiyuan');
      expect(updated.name, contains('- Flutter Developer'));
    });

    test('deleteUser(id) menghapus user', () async {
      final success = await ApiService.deleteUser(1518);
      expect(success, true);
    });
  });
}
