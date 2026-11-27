import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String storageKey = 'admins_cache_data';

  // ID Admin hasil perhitungan NIM: 792 + N (NIM 20240801091 -> 3 digit terakhir 091 -> angka tengah 9 digeser ke belakang -> 019 = 19 -> 792 + 19 = 811)
  static const int adminIdNim = 811;
  static const int adminIdNimAlt = 883; // 792 + 91 (jika tanpa geser)

  // Data default awal Admin
  static final List<Map<String, dynamic>> _defaultAdmins = [
    {
      'id': 811, // ID Admin sesuai rumus 792 + N (792 + 19)
      'name': 'Nunezco Esiyuan (Admin Utama)',
      'email': 'nunezco.admin@esaunggul.ac.id',
      'department': 'Mobile Development & System Security',
    },
    {
      'id': 101,
      'name': 'Alexander Pierce',
      'email': 'a.pierce@enterprise.com',
      'department': 'Information Technology',
    },
    {
      'id': 102,
      'name': 'Sarah Connor',
      'email': 's.connor@cyberdyne.org',
      'department': 'Cyber Security',
    },
    {
      'id': 103,
      'name': 'Michael Scott',
      'email': 'm.scott@dundermifflin.com',
      'department': 'Regional Operations',
    },
    {
      'id': 104,
      'name': 'Diana Prince',
      'email': 'diana.p@themyscira.gov',
      'department': 'Human Resources',
    },
    {
      'id': 883, // Opsi cadangan rumus NIM (792 + 91)
      'name': 'Nunezco E. (Admin IT Ops)',
      'email': 'nunezco.ops@esaunggul.ac.id',
      'department': 'Cloud Infrastructure & DevOps',
    },
  ];

  // Helper membaca data admin dari SharedPreferences
  static Future<List<Map<String, dynamic>>> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(storageKey);
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached);
        if (decoded is List) {
          return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error loading admin cache: $e');
    }
    return List<Map<String, dynamic>>.from(_defaultAdmins);
  }

  // Helper menyimpan data admin ke SharedPreferences
  static Future<void> _saveData(List<Map<String, dynamic>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving admin cache: $e');
    }
  }

  // ==========================================================
  // METHOD SESUAI KETENTUAN TUGAS B:
  // ==========================================================

  // 1. Method getAdmins() untuk mengambil seluruh data Admin
  static Future<List<Admin>> getAdmins() async {
    // Simulasi delay jaringan
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      // Mencoba request HTTP jika ada endpoint remote
      final response = await http
          .get(Uri.parse('$baseUrl/users'))
          .timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        // remote response berhasil
      }
    } catch (_) {
      // abaikan offline / endpoint khusus
    }

    final dataList = await _loadData();
    return dataList.map((item) => Admin.fromJson(item)).toList();
  }

  // 2. Method getAdmin(id) untuk mengambil satu data Admin berdasarkan ID
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final dataList = await _loadData();
    final found = dataList.firstWhere(
      (element) => element['id'] == id,
      orElse: () => {},
    );

    if (found.isNotEmpty) {
      return Admin.fromJson(found);
    }

    throw Exception('Data Admin dengan ID $id tidak ditemukan!');
  }

  // 3. Method deleteAdmin(id) untuk menghapus data Admin berdasarkan ID
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      // Kirim HTTP DELETE request (simulasi endpoint REST)
      await http.delete(
        Uri.parse('$baseUrl/users/$id'),
      ).timeout(const Duration(seconds: 2));
    } catch (_) {}

    final dataList = await _loadData();
    final index = dataList.indexWhere((element) => element['id'] == id);

    if (index != -1) {
      dataList.removeAt(index);
      await _saveData(dataList);
      return true;
    }

    return false;
  }

  // Tambahan: Method untuk menambahkan Admin baru (opsional untuk testing)
  static Future<Admin> createAdmin(Admin admin) async {
    final dataList = await _loadData();
    dataList.removeWhere((element) => element['id'] == admin.id);
    dataList.add(admin.toJson());
    await _saveData(dataList);
    return admin;
  }

  // Tambahan: Reset daftar Admin ke data awal
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
