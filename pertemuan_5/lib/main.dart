import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Nama: Nunezco Esiyuan Setyantoro Adjie
// NIM : 20240801091 (Ganjil -> 3 Digit Terakhir NIM: 091)

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pencatatan Stok - Nunezco',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const StokBarangScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class StokBarangScreen extends StatefulWidget {
  const StokBarangScreen({Key? key}) : super(key: key);

  @override
  _StokBarangScreenState createState() => _StokBarangScreenState();
}

class _StokBarangScreenState extends State<StokBarangScreen> {
  final _formKey = GlobalKey<FormState>();

  // 1. Controller untuk 5 input field
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _tglMasukController = TextEditingController();
  final TextEditingController _tglKeluarController = TextEditingController();
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();

  Future<void> _simpanBarang() async {
    // 4. Validasi input
    if (_formKey.currentState!.validate()) {
      try {
        // 3. Konversi String ke Integer
        int kodeBarang = int.parse(_kodeController.text);
        int jumlahStok = int.parse(_stokController.text);

        // 5. Simpan ke collection stok_barang di Firestore
        await FirebaseFirestore.instance.collection('stok_barang').add({
          'nama_barang': _namaController.text,
          'tanggal_masuk': _tglMasukController.text,
          'tanggal_keluar': _tglKeluarController.text,
          'kode_barang': kodeBarang, // Integer
          'jumlah_stok': jumlahStok, // Integer
          'waktu': FieldValue.serverTimestamp(), // Server Timestamp
        });

        // 6. Notifikasi berhasil & kosongkan form
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data barang berhasil disimpan!'),
            backgroundColor: Colors.green,
          ),
        );

        _namaController.clear();
        _tglMasukController.clear();
        _tglKeluarController.clear();
        _kodeController.clear();
        _stokController.clear();

      } catch (e) {
        // 7. Notifikasi gagal
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _tglMasukController.dispose();
    _tglKeluarController.dispose();
    _kodeController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Stok Barang - Nunezco'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Field 1: Nama Barang (Inisial N)
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Wajib diisi';
                  if (!value.trim().toLowerCase().startsWith('n')) {
                    return 'Nama Barang harus diawali inisial N';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field 2: Tanggal Masuk
              TextFormField(
                controller: _tglMasukController,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Masuk Barang',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Field 3: Tanggal Keluar
              TextFormField(
                controller: _tglKeluarController,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Keluar Barang',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Field 4: Kode Barang (Min 6 angka, diakhiri 3 digit NIM: 091)
              TextFormField(
                controller: _kodeController,
                decoration: const InputDecoration(
                  labelText: 'Kode Barang (Min 6 angka, diakhiri 091.)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Wajib diisi';
                  if (int.tryParse(value) == null) {
                    return 'Kode Barang harus berupa angka bulat';
                  }
                  if (value.length < 6) {
                    return 'Kode Barang minimal 6 angka';
                  }
                  if (!value.endsWith('091')) {
                    return '3 angka terakhir harus digit NIM ganjil kamu (091)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field 5: Jumlah Stok (Integer, tidak boleh negatif)
              TextFormField(
                controller: _stokController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Stok',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Wajib diisi';
                  int? stok = int.tryParse(value);
                  if (stok == null) return 'Harus berupa angka bulat';
                  if (stok < 0) return 'Jumlah stok tidak boleh negatif';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _simpanBarang,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan Barang', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}