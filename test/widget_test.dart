import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trive_app/main.dart';
import 'package:trive_app/utils/constants.dart';

import 'fake_api.dart';

Future<void> _useSmallScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(320, 480));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  setUp(() {
    AppConstants.useDemoMode = false;
  });

  testWidgets('halaman login Trive tampil saat belum ada sesi', (
    WidgetTester tester,
  ) async {
    await _useSmallScreen(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const TriveApp());
    await tester.pumpAndSettle();

    expect(find.text('Trive'), findsOneWidget);
    expect(find.text('Plan your trip, live the travel.'), findsOneWidget);
    expect(find.text('Masuk ke akunmu'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
  });

  testWidgets(
    'sesi tersimpan membuka Explore, detail, kelola data, dan logout',
    (WidgetTester tester) async {
      await _useSmallScreen(tester);
      SharedPreferences.setMockInitialValues(<String, Object>{
        'auth_token': 'mock-token',
      });
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        await tester.pumpWidget(const TriveApp());
        await tester.pumpAndSettle();

        expect(find.text('Explore'), findsWidgets);
        expect(find.text('Pantai Kuta'), findsOneWidget);
        expect(find.text('Candi Borobudur'), findsOneWidget);
        expect(find.text('Rp 50.000'), findsOneWidget);
        expect(find.text('Kategori'), findsOneWidget);
        expect(find.text('Kota'), findsOneWidget);
        expect(find.text('Tambah destinasi'), findsOneWidget);

        await tester.ensureVisible(find.text('Pantai Kuta'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pantai Kuta'));
        await tester.pumpAndSettle();

        expect(find.text('Detail Destinasi'), findsOneWidget);
        expect(find.text('Pantai populer dengan sunset.'), findsOneWidget);
        expect(find.text('Rp 50.000'), findsOneWidget);
        expect(find.text('Ubah destinasi'), findsOneWidget);
        expect(find.text('Hapus destinasi'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kategori'));
        await tester.pumpAndSettle();
        expect(find.text('Kelola Kategori'), findsOneWidget);
        expect(find.text('Pantai'), findsOneWidget);
        expect(find.text('Sejarah'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kota'));
        await tester.pumpAndSettle();
        expect(find.text('Kelola Kota'), findsOneWidget);
        expect(find.text('Badung'), findsOneWidget);
        expect(find.text('Magelang'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Trip'));
        await tester.pumpAndSettle();
        expect(find.text('Rencanakan trip'), findsOneWidget);

        await tester.tap(find.text('Budget'));
        await tester.pumpAndSettle();
        expect(find.text('Persiapan & Pengeluaran'), findsOneWidget);
        expect(find.text('Tiket pesawat'), findsOneWidget);
        expect(find.text('Packing list'), findsOneWidget);
        expect(find.text('Budget'), findsWidgets);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Profil kamu'), findsOneWidget);

        final Finder logoutButton = find.widgetWithText(
          OutlinedButton,
          'Keluar',
        );
        await tester.ensureVisible(logoutButton);
        await tester.pumpAndSettle();
        await tester.tap(logoutButton);
        await tester.pumpAndSettle();
        expect(find.text('Keluar dari Trive?'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'Batal'));
        await tester.pumpAndSettle();
        expect(find.text('Keluar dari Trive?'), findsNothing);

        await tester.tap(logoutButton);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
        await tester.pumpAndSettle();

        expect(find.text('Masuk ke akunmu'), findsOneWidget);
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('auth_token'), isNull);
      }, () => fake.client);
    },
  );

  testWidgets('pengguna dapat menambah, mengubah, dan menghapus kategori', (
    WidgetTester tester,
  ) async {
    await _useSmallScreen(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'auth_token': 'mock-token',
    });
    final FakeApi fake = FakeApi();

    await http.runWithClient(() async {
      await tester.pumpWidget(const TriveApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Kategori'), findsOneWidget);

      await tester.tap(find.text('Tambah kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Kategori'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Budaya');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Wisata budaya dan sejarah.',
      );
      await tester.ensureVisible(find.text('Tambah kategori'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah kategori'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori berhasil ditambahkan.'), findsOneWidget);
      expect(find.text('Kelola Kategori'), findsOneWidget);
      expect(find.text('Budaya'), findsOneWidget);
      expect(
        fake.categories.any(
          (Map<String, dynamic> item) => item['name'] == 'Budaya',
        ),
        isTrue,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Budaya'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Kategori'), findsOneWidget);
      expect(find.text('Wisata budaya dan sejarah.'), findsOneWidget);

      await tester.ensureVisible(find.text('Ubah kategori'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Kategori'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Budaya Lokal');
      await tester.ensureVisible(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori berhasil diperbarui.'), findsOneWidget);
      expect(find.text('Detail Kategori'), findsOneWidget);
      expect(find.text('Budaya Lokal'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Hapus kategori'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus kategori'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus kategori?'), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori berhasil dihapus.'), findsOneWidget);
      expect(find.text('Kelola Kategori'), findsOneWidget);
      expect(find.text('Budaya Lokal'), findsNothing);
      expect(
        fake.categories.any(
          (Map<String, dynamic> item) => item['name'] == 'Budaya Lokal',
        ),
        isFalse,
      );
    }, () => fake.client);
  });

  testWidgets(
    'pengguna dapat menambah destinasi dengan pilihan kategori dan kota',
    (WidgetTester tester) async {
      await _useSmallScreen(tester);
      SharedPreferences.setMockInitialValues(<String, Object>{
        'auth_token': 'mock-token',
      });
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        await tester.pumpWidget(const TriveApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tambah destinasi'));
        await tester.pumpAndSettle();
        expect(find.text('Tambah Destinasi'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).at(0), 'Danau Toba');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Sumatera Utara',
        );
        await tester.enterText(find.byType(TextFormField).at(2), '25000');
        await tester.enterText(
          find.byType(TextFormField).at(4),
          'Danau vulkanik yang indah.',
        );

        final Finder categoryDropdown = find
            .byType(DropdownButtonFormField<int>)
            .at(0);
        await tester.ensureVisible(categoryDropdown);
        await tester.pumpAndSettle();
        await tester.tap(categoryDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pantai').last);
        await tester.pumpAndSettle();

        final Finder cityDropdown = find
            .byType(DropdownButtonFormField<int>)
            .at(1);
        await tester.ensureVisible(cityDropdown);
        await tester.pumpAndSettle();
        await tester.tap(cityDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Badung').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Tambah destinasi'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tambah destinasi'));
        await tester.pumpAndSettle();

        expect(find.text('Destinasi berhasil ditambahkan.'), findsOneWidget);
        expect(find.text('Explore'), findsWidgets);
        expect(fake.destinations, hasLength(3));
        final Map<String, dynamic> created = fake.destinations.last;
        expect(created['name'], 'Danau Toba');
        expect(created['location'], 'Sumatera Utara');
        expect(created['ticket_price'], 25000);
        expect(created['category_id'], 1);
        expect(created['city_id'], 1);

        await tester.scrollUntilVisible(
          find.text('Danau Toba'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Danau Toba'), findsOneWidget);
      }, () => fake.client);
    },
  );
}
