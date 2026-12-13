import 'package:app_smart_pantry/core/math_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DiscreteMathEngine - Operasi Himpunan (Set<String>)', () {
    test('Normalisasi kunci case-insensitive', () {
      expect(DiscreteMathEngine.normalizeKey('  Tepung Terigu '), 'tepung_terigu');
      expect(DiscreteMathEngine.normalizeKey('TELUR'), 'telur');
    });

    test('Kardinalitas, Himpunan Kosong, Bagian, Sama, Ekuivalen, Saling Lepas', () {
      final empty = <String>{};
      final a = {'telur', 'tepung'};
      final b = {'tepung', 'telur'};
      final c = {'telur', 'tepung', 'susu'};
      final d = {'udang', 'kacang'};

      expect(DiscreteMathEngine.isEmptySet(empty), isTrue);
      expect(DiscreteMathEngine.cardinality(c), 3);
      expect(DiscreteMathEngine.isSubset(a, c), isTrue);
      expect(DiscreteMathEngine.isProperSubset(a, c), isTrue);
      expect(DiscreteMathEngine.areEqualSets(a, b), isTrue);
      expect(DiscreteMathEngine.areEquivalentSets(a, d), isTrue); // |a|=|d|=2
      expect(DiscreteMathEngine.areDisjoint(c, d), isTrue);
    });

    test('Gabungan, Irisan, Selisih, dan Beda Setangkup (⊕)', () {
      final r1 = {'telur', 'tepung', 'susu'};
      final r2 = {'telur', 'gula', 'kopi'};

      expect(
        DiscreteMathEngine.setUnion(r1, r2),
        {'telur', 'tepung', 'susu', 'gula', 'kopi'},
      );
      expect(DiscreteMathEngine.setIntersection(r1, r2), {'telur'});
      expect(DiscreteMathEngine.setDifference(r1, r2), {'tepung', 'susu'});
      expect(
        DiscreteMathEngine.symmetricDifference(r1, r2),
        {'tepung', 'susu', 'gula', 'kopi'},
      );
    });

    test('Perampatan Gabungan dan Perampatan Irisan', () {
      final sets = [
        {'telur', 'tepung', 'gula'},
        {'telur', 'bawang', 'kecap'},
        {'telur', 'mentega', 'gula'},
      ];
      expect(DiscreteMathEngine.generalizedIntersection(sets), {'telur'});
      expect(
        DiscreteMathEngine.generalizedUnion(sets),
        {'telur', 'tepung', 'gula', 'bawang', 'kecap', 'mentega'},
      );
      expect(DiscreteMathEngine.generalizedIntersection(const []), isEmpty);
    });
  });

  group('DiscreteMathEngine - Himpunan Kuasa / Power Set P(M)', () {
    test('Kardinalitas selalu tepat 2^n termasuk Himpunan Kosong ∅', () {
      expect(DiscreteMathEngine.generatePowerSet(<String>{}).length, 1);

      final menu4 = {'kopi', 'roti', 'kentang', 'esteh'};
      final ps4 = DiscreteMathEngine.generatePowerSet(menu4);
      expect(ps4.length, 16); // 2^4 = 16
      expect(ps4.first, isEmpty); // ∅ ∈ P(M)
      expect(ps4.last, menu4); // M ∈ P(M)

      final filtered = DiscreteMathEngine.filterPowerSetByCardinality(
        ps4,
        minCardinality: 2,
        maxCardinality: 3,
      );
      // C(4,2) + C(4,3) = 6 + 4 = 10 paket
      expect(filtered.length, 10);
    });

    test('10 item menghasilkan tepat 1024 kombinasi dan Power Set Guard menolak > 12', () {
      final menu10 = {for (var i = 0; i < 10; i++) 'm_$i'};
      final ps10 = DiscreteMathEngine.generatePowerSet(menu10);
      expect(ps10.length, 1024);

      final menu13 = {for (var i = 0; i < 13; i++) 'm_$i'};
      expect(
        () => DiscreteMathEngine.generatePowerSet(menu13),
        throwsArgumentError,
      );
    });
  });

  group('DiscreteMathEngine - Multiset & Performa NFR (< 100 ms)', () {
    test('Operasi Irisan, Gabungan, Penjumlahan, dan Selisih bebas stok negatif', () {
      final pantry = {'telur': 6, 'tepung': 500};
      final recipe = {'telur': 2, 'tepung': 600, 'susu': 250};

      expect(
        DiscreteMathEngine.multisetIntersection(pantry, recipe),
        {'telur': 2, 'tepung': 500},
      );
      expect(
        DiscreteMathEngine.multisetUnion(pantry, recipe),
        {'telur': 6, 'tepung': 600, 'susu': 250},
      );
      // Selisih pantry \ recipe tidak pernah negatif (tepung 500 - 600 -> 0 / terhapus dari support)
      final remaining = DiscreteMathEngine.multisetDifference(pantry, recipe);
      expect(remaining, {'telur': 4});
      expect(remaining.values.every((v) => v > 0), isTrue);

      // Kekurangan belanja: recipe \ pantry
      final shortage = DiscreteMathEngine.multisetDifference(recipe, pantry);
      expect(shortage, {'tepung': 100, 'susu': 250});

      // Penjumlahan belanja: S +_m Belanja memenuhi resep 100%
      final restocked = DiscreteMathEngine.multisetSum(pantry, shortage);
      expect(DiscreteMathEngine.isSubMultiset(recipe, restocked), isTrue);
    });

    test('NFR Performa: 500 bahan & 100 resep selesai dalam < 100 ms', () {
      final largePantry = {
        for (var i = 0; i < 500; i++) 'bahan_$i': (i % 20) + 1,
      };
      final hundredRecipes = List.generate(
        100,
        (r) => {
          for (var j = 0; j < 8; j++) 'bahan_${(r * 7 + j) % 600}': (j % 5) + 1,
        },
      );
      final allergens = {'bahan_13', 'bahan_42'};

      final sw = Stopwatch()..start();
      for (var i = 0; i < hundredRecipes.length; i++) {
        DiscreteMathEngine.evaluateRecipe(
          recipeId: 'r_$i',
          pantryMultiset: largePantry,
          recipeMultiset: hundredRecipes[i],
          allergenSet: allergens,
        );
      }
      sw.stop();

      expect(sw.elapsedMilliseconds, lessThan(100));
    });
  });
}
