import 'package:app_smart_pantry/main.dart';
import 'package:app_smart_pantry/state/pantry_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Smart Pantry v1.1 Zero-Math default UI, Academic Mode Math Inspector toggle, and responsive flows',
      (WidgetTester tester) async {
    // 1. Uji pada resolusi Desktop / Proyektor (1280x800)
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = PantryController(enablePersistence: false)
      ..loadSampleData(silent: true);

    await tester.pumpWidget(SmartPantryApp(controller: controller));
    await tester.pumpAndSettle();

    // PRD v1.1 FR-5.1: Mode Akademik & Math Inspector MATI secara default
    expect(controller.isAcademicMode, isFalse);
    expect(find.text('Math Inspector'), findsNothing);
    expect(find.text('Multiset S'), findsNothing);
    expect(find.text('|S|'), findsNothing);
    expect(find.text('Power Set P(M)'), findsNothing);

    // PRD v1.1 §2: Navigasi & Kartu Stat menggunakan bahasa ramah pengguna awam
    expect(find.text('Stok Dapur'), findsAtLeastNWidgets(2));
    expect(find.text('Jenis Bahan'), findsOneWidget);
    expect(find.text('Total Unit Stok'), findsOneWidget);
    expect(find.text('Resep Siap Masak'), findsOneWidget);
    expect(find.text('Bahan Ditampilkan'), findsOneWidget);

    // Pindah ke tab Resep & Alergen
    await tester.tap(find.text('Resep & Alergen').first);
    await tester.pumpAndSettle();
    expect(find.text('Alergi & Pantangan'), findsOneWidget);

    // Eksekusi "Masak Sekarang" pada salah satu resep Siap Masak
    final initialEggQty = controller.pantryMultiset['telur']!;
    final cookButtonFinder = find.text('Masak Sekarang');
    final recipesScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('screen-recipes')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      cookButtonFinder,
      200.0,
      scrollable: recipesScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(cookButtonFinder.first);
    await tester.pumpAndSettle();
    expect(controller.pantryMultiset['telur']!, lessThan(initialEggQty));

    // Uji sub-fitur Bandingkan 2 Resep (Zero-Math label secara default)
    final compareTabFinder = find.text('Bandingkan 2 Resep');
    await tester.scrollUntilVisible(
      compareTabFinder,
      -200.0,
      scrollable: recipesScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(compareTabFinder);
    await tester.pumpAndSettle();
    expect(find.text('Bahan Berbeda'), findsOneWidget);

    // Pindah ke tab Rencana Makan
    await tester.tap(find.text('Rencana Makan'));
    await tester.pumpAndSettle();
    expect(find.text('Rencana Makan & Daftar Belanja'), findsOneWidget);
    expect(find.text('Bahan Wajib Ada'), findsAtLeastNWidgets(1));

    // Pindah ke tab Paket Promo
    await tester.tap(find.text('Paket Promo'));
    await tester.pumpAndSettle();
    expect(find.text('Generator Paket Promo'), findsOneWidget);
    // 4 menu default dengan 2 <= |P| <= 3 menghasilkan 10 paket
    expect(controller.totalPowerSetCount, 16);
    expect(controller.generatedBundlePackages.length, 10);

    // 2. Uji sakelar Mode Akademik (PRD v1.1 FR-5.2) — Math Inspector tetap dipertahankan!
    // Tunggu SnackBar sebelumnya tertutup agar tidak menutupi footer sidebar.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Mode Akademik'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('academic-mode-switch')));
    await tester.pumpAndSettle();

    expect(controller.isAcademicMode, isTrue);
    expect(find.text('Math Inspector'), findsOneWidget);
    expect(find.text('Power Set P(M)'), findsOneWidget);
    expect(find.textContaining('Lihat Logika Matematika'), findsOneWidget);

    // Uji tombol PEMBUAT beserta informasi kelompok & anggota
    expect(find.text('PEMBUAT'), findsOneWidget);
    await tester.tap(find.text('PEMBUAT'));
    await tester.pumpAndSettle();
    expect(find.text('Matematika Diskrit E'), findsOneWidget);
    expect(find.text('Anggota :'), findsOneWidget);
    expect(find.text('Rafif Abrar - D1041251126'), findsOneWidget);
    expect(find.text('Richy Triyono - D1041251138'), findsOneWidget);
    expect(find.text('Kevin Kong - D1041251144'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Tutup'),
      ),
    );
    await tester.pumpAndSettle();

    // 3. Uji pada resolusi Mobile kecil (375x812) bebas overflow
    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('PEMBUAT'), findsOneWidget);
  });
}
