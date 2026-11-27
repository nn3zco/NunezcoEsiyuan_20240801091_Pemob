import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String storageKey = 'users_cache_data';

  // Data default awal User
  static final List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'address': {'city': 'Gwenborough'}
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'address': {'city': 'Wisokyburgh'}
    },
    {
      'id': 3,
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'address': {'city': 'McKenziehaven'}
    },
    {
      'id': 4,
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'address': {'city': 'South Elvis'}
    },
    {
      'id': 5,
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'address': {'city': 'Roscoeview'}
    },
    {
      'id': 6,
      'name': 'Mrs. Dennis Schulist',
      'email': 'Karley_Dach@jasper.info',
      'address': {'city': 'South Christy'}
    },
    {
      'id': 7,
      'name': 'Kurtis Weissnat',
      'email': 'Telly.Hoeger@billy.biz',
      'address': {'city': 'Howemouth'}
    },
    {
      'id': 8,
      'name': 'Nicholas Runolfsdottir V',
      'email': 'Sherwood@rosamond.me',
      'address': {'city': 'Aliyaview'}
    },
    {
      'id': 9,
      'name': 'Glenna Reichert',
      'email': 'Chaim_McDermott@dana.io',
      'address': {'city': 'Bartholomebury'}
    },
    {
      'id': 10,
      'name': 'Clementina DuBuque',
      'email': 'Rey.Padberg@karina.biz',
      'address': {'city': 'Lebsackbury'}
    },
    {
      'id': 1518, // ID dari NIM Mahasiswa (1499 + 19)
      'name': 'Nunezco Esiyuan (NIM 20240801091)',
      'email': 'nunezco@student.esaunggul.ac.id',
      'address': {'city': 'Jakarta'}
    },
  ];

  // Helper membaca data tersimpan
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
      debugPrint('Error loading user cache: $e');
    }
    return List<Map<String, dynamic>>.from(_defaultUsers);
  }

  // Helper menyimpan data
  static Future<void> _saveData(List<Map<String, dynamic>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving user cache: $e');
    }
  }

  // GET: Mengambil seluruh data User
  static Future<List<User>> getUsers() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> listJson = jsonDecode(response.body);
        final remoteUsers = listJson.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();

        // Gabungkan dengan user baru dari cache jika ada
        final cachedData = await _loadData();
        final cachedCustom = cachedData.where((element) {
          final id = element['id'];
          return id > 10;
        }).map((e) => User.fromJson(e));

        final allUsersMap = <int, User>{};
        for (var u in remoteUsers) {
          allUsersMap[u.id] = u;
        }
        for (var u in cachedCustom) {
          allUsersMap[u.id] = u;
        }
        return allUsersMap.values.toList();
      }
    } catch (_) {
      // Fallback ke local cache jika offline / CORS
    }

    final cached = await _loadData();
    return cached.map((e) => User.fromJson(e)).toList();
  }

  // GET: Mengambil satu data User berdasarkan ID
  static Future<User> getUser(int id) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users/$id'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data);
      }
    } catch (_) {
      // Fallback ke cache lokal
    }

    final dataList = await _loadData();
    final found = dataList.firstWhere(
      (element) => element['id'] == id,
      orElse: () => {},
    );

    if (found.isNotEmpty) {
      return User.fromJson(found);
    }

    throw Exception('User dengan ID $id tidak ditemukan!');
  }

  // POST: Menambahkan User baru berdasarkan ID dari NIM (1499 + N = 1518)
  static Future<User> createUser(
    String name,
    String email, {
    String city = 'Jakarta',
    int? customId,
  }) async {
    final newId = customId ?? 1518; // Default ID dari NIM

    final payload = {
      'id': newId,
      'name': name,
      'email': email,
      'address': {'city': city},
    };

    try {
      await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    // Simpan ke storage lokal agar muncul di UI
    final dataList = await _loadData();
    dataList.removeWhere((element) => element['id'] == newId);
    dataList.add(payload);
    await _saveData(dataList);

    return User.fromJson(payload);
  }

  // PUT: Memperbarui nama dan email User
  static Future<User> updateUser(
    int id,
    String name,
    String email, {
    String city = 'Jakarta',
  }) async {
    final payload = {
      'id': id,
      'name': name,
      'email': email,
      'address': {'city': city},
    };

    try {
      await http.put(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    final dataList = await _loadData();
    final index = dataList.indexWhere((element) => element['id'] == id);
    if (index != -1) {
      dataList[index] = payload;
    } else {
      dataList.add(payload);
    }
    await _saveData(dataList);

    return User.fromJson(payload);
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks " - Flutter Developer"
  static Future<User> patchUser(
    int id,
    String baseName,
  ) async {
    final newName = baseName.contains('- Flutter Developer')
        ? baseName
        : '$baseName - Flutter Developer';

    final payload = {'name': newName};

    try {
      await http.patch(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    final dataList = await _loadData();
    final index = dataList.indexWhere((element) => element['id'] == id);
    if (index != -1) {
      dataList[index]['name'] = newName;
      await _saveData(dataList);
      return User.fromJson(dataList[index]);
    } else {
      final user = {
        'id': id,
        'name': newName,
        'email': 'developer@esaunggul.ac.id',
        'address': {'city': 'Jakarta'}
      };
      dataList.add(user);
      await _saveData(dataList);
      return User.fromJson(user);
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  static Future<bool> deleteUser(int id) async {
    try {
      await http.delete(
        Uri.parse('$baseUrl/users/$id'),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {}

    final dataList = await _loadData();
    final index = dataList.indexWhere((element) => element['id'] == id);
    if (index != -1) {
      dataList.removeAt(index);
      await _saveData(dataList);
      return true;
    }
    return true; // Berhasil request delete
  }

  // Reset data ke default awal
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
