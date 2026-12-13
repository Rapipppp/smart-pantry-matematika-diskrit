import 'package:app_smart_pantry/main.dart';
import 'package:app_smart_pantry/state/pantry_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Smart Pantry Desktop & Mobile interactive flows work without overflow',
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

    // Memastikan halaman Pantry Multiset S tampil bersama Math Inspector
    expect(find.text('Inventaris Dapur (Multiset S)'), findsOneWidget);
    expect(find.text('Math Inspector'), findsOneWidget);

    // Pindah ke tab Resep & Alergen
    await tester.tap(find.text('Resep & Alergen'));
    await tester.pumpAndSettle();
    expect(find.text('Pencocokan Resep & Analisis Himpunan'), findsOneWidget);

    // Eksekusi "Masak Sekarang" pada salah satu resep Siap Masak
    final initialEggQty = controller.pantryMultiset['telur']!;
    final cookButtonFinder = find.text('Masak Sekarang (S \\_m R)');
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

    // Uji sub-fitur Diagram Venn Beda Setangkup (R₁ ⊕ R₂)
    final vennTabFinder = find.text('Bandingkan 2 Resep (R₁ ⊕ R₂)');
    await tester.scrollUntilVisible(
      vennTabFinder,
      -200.0,
      scrollable: recipesScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(vennTabFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Diagram Venn Interaktif'), findsOneWidget);

    // Pindah ke tab Meal Plan & Belanja
    await tester.tap(find.text('Meal Plan & Belanja'));
    await tester.pumpAndSettle();
    expect(find.text('Meal Planner & Daftar Belanja Eksak'), findsOneWidget);

    // Pindah ke tab Paket Bundling (Power Set)
    await tester.tap(find.text('Paket Bundling'));
    await tester.pumpAndSettle();
    expect(find.text('Generator Paket Bundling (Power Set)'), findsOneWidget);
    // 4 menu default dengan 2 <= |P| <= 3 menghasilkan 10 paket
    expect(controller.totalPowerSetCount, 16);
    expect(controller.generatedBundlePackages.length, 10);

    // 2. Uji pada resolusi Mobile kecil (375x812) bebas overflow
    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
