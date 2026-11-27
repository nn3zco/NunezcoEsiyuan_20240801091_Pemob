import 'package:flutter_test/flutter_test.dart';
import 'package:pertemuan_8/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Memverifikasi UI Utama MyApp dan Navigasi Tab', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // Verifikasi teks header app bar
    expect(find.text('Praktikum 8: User & Admin API'), findsOneWidget);
    expect(find.textContaining('NIM: 20240801091'), findsWidgets);

    // Verifikasi tombol navigasi bar
    expect(find.text('Daftar User'), findsOneWidget);
    expect(find.text('Daftar Admin'), findsOneWidget);
    expect(find.text('CRUD Tester'), findsOneWidget);
  });
}
