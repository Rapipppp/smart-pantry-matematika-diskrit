import 'dart:collection';
import 'dart:math' as math;

/// Status pencocokan resep sesuai Alur 1 pada PRD:
/// - [ready]    : Siap Masak (R ⊆_m S)
/// - [partial]  : Kurang Sebagian (R ∩ S ≠ ∅ namun R ⊈_m S)
/// - [disjoint] : Tidak Tersedia / Saling Lepas (R ∩ S = ∅)
enum RecipeMatchStatus {
  ready,
  partial,
  disjoint,
}

/// Hasil evaluasi matematis lengkap antara stok Pantry (Multiset S),
/// Resep (Multiset R), dan Himpunan Alergen (Set A).
class RecipeEvaluation {
  const RecipeEvaluation({
    required this.recipeId,
    required this.status,
    required this.recipeSet,
    required this.ownedSet,
    required this.missingTypeSet,
    required this.matchedAllergens,
    required this.usableMultiset,
    required this.shortageMultiset,
    required this.setMatchPercentage,
    required this.multisetMatchPercentage,
    required this.isTypeSubset,
    required this.isMultisetSubset,
  });

  final String recipeId;
  final RecipeMatchStatus status;

  /// R_set = supp(R)
  final Set<String> recipeSet;

  /// S_set ∩ R_set (jenis bahan yang sudah dimiliki)
  final Set<String> ownedSet;

  /// R_set \ S_set (jenis bahan yang sama sekali belum ada di pantry)
  final Set<String> missingTypeSet;

  /// R_set ∩ A (irisan resep dengan himpunan alergen)
  final Set<String> matchedAllergens;

  /// S ∩_m R (kuantitas bahan resep yang saat ini terpenuhi)
  final Map<String, int> usableMultiset;

  /// R \_m S (selisih multiset: kuantitas bahan yang kurang untuk belanja)
  final Map<String, int> shortageMultiset;

  /// (|S ∩ R| / |R|) * 100% sesuai FR-2.3
  final double setMatchPercentage;

  /// Rasio pemenuhan kuantitas multiset
  final double multisetMatchPercentage;

  /// Apakah seluruh jenis bahan tersedia (R_set ⊆ S_set)
  final bool isTypeSubset;

  /// Apakah jenis dan kuantitas mencukupi (R ⊆_m S)
  final bool isMultisetSubset;

  /// Resep aman dari alergen jika saling lepas: R ∩ A = ∅
  bool get isAllergenSafe => matchedAllergens.isEmpty;

  /// Kasus menarik akademik: jenis bahan lengkap (R ⊆ S), tapi takaran kurang (R ⊈_m S)
  bool get hasTypesButInsufficientQty => isTypeSubset && !isMultisetSubset;
}

/// Hasil perbandingan 2 resep (FR-2.4 & Konsep Himpunan Sama/Ekuivalen).
class RecipeComparisonResult {
  const RecipeComparisonResult({
    required this.setA,
    required this.setB,
    required this.unionSet,
    required this.intersectionSet,
    required this.onlyASet,
    required this.onlyBSet,
    required this.symmetricDiffSet,
    required this.areEqualSets,
    required this.areEquivalentSets,
    required this.areDisjointSets,
    required this.areEqualMultisets,
  });

  final Set<String> setA;
  final Set<String> setB;
  final Set<String> unionSet;
  final Set<String> intersectionSet;
  final Set<String> onlyASet;
  final Set<String> onlyBSet;
  final Set<String> symmetricDiffSet;
  final bool areEqualSets;
  final bool areEquivalentSets;
  final bool areDisjointSets;
  final bool areEqualMultisets;
}

/// Mesin Matematika Diskrit Murni (Set & Multiset Engine).
/// Secara eksplisit menggunakan tipe data bawaan Dart `Set<String>` (kompleksitas O(1))
/// untuk operasi himpunan dan `Map<String, int>` untuk operasi multiset.
class DiscreteMathEngine {
  DiscreteMathEngine._();

  /// Batas aman Power Set sesuai NFR Keamanan Komputasi (2^10 = 1024, maks keras 12).
  static const int uiMaxPowerSetItems = 10;
  static const int hardMaxPowerSetItems = 12;

  // ===========================================================================
  // 1. NORMALISASI ELEMEN & PENYAJIAN NOTASI
  // ===========================================================================

  /// Menormalisasi nama bahan menjadi kunci unik case-insensitive (FR-1.2).
  /// Contoh: "  Tepung Terigu " -> "tepung_terigu"
  static String normalizeKey(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) return '';
    return trimmed
        .replaceAll(RegExp(r'[^a-z0-9\s_-]'), '')
        .replaceAll(RegExp(r'[\s-]+'), '_');
  }

  /// Mengubah kunci ter-normalisasi menjadi label rapi untuk tampilan.
  /// Contoh: "tepung_terigu" -> "Tepung Terigu"
  static String formatElementLabel(String key, [Map<String, String>? customLabels]) {
    if (customLabels != null && customLabels.containsKey(key)) {
      return customLabels[key]!;
    }
    if (key.isEmpty) return '';
    return key
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  /// Penyajian Himpunan secara Tabulasi/Enumerasi: {Telur, Tepung Terigu} atau ∅.
  static String formatSetNotation(
    Set<String> set, {
    Map<String, String>? labels,
    int? maxPreview,
  }) {
    if (set.isEmpty) return '∅';
    final sorted = set.toList()..sort();
    final mapped = sorted.map((k) => formatElementLabel(k, labels)).toList();
    if (maxPreview != null && mapped.length > maxPreview) {
      final head = mapped.take(maxPreview).join(', ');
      return '{$head, … +${mapped.length - maxPreview} lainnya}';
    }
    return '{${mapped.join(', ')}}';
  }

  /// Penyajian Multiset formal sesuai PRD FR-5.2: {6·Telur, 500·Tepung Terigu} atau ∅.
  static String formatMultisetNotation(
    Map<String, int> multiset, {
    Map<String, String>? labels,
    Map<String, String>? units,
    bool includeUnits = false,
    int? maxPreview,
  }) {
    final clean = sanitizeMultiset(multiset);
    if (clean.isEmpty) return '∅';
    final keys = clean.keys.toList()..sort();
    final entries = keys.map((k) {
      final qty = clean[k]!;
      final name = formatElementLabel(k, labels);
      if (includeUnits && units != null && (units[k]?.isNotEmpty ?? false)) {
        return '$qty ${units[k]}·$name';
      }
      return '$qty·$name';
    }).toList();

    if (maxPreview != null && entries.length > maxPreview) {
      final head = entries.take(maxPreview).join(', ');
      return '{$head, … +${entries.length - maxPreview} lainnya}';
    }
    return '{${entries.join(', ')}}';
  }

  // ===========================================================================
  // 2. OPERASI HIMPUNAN MURNI (DART Set<String>)
  // ===========================================================================

  /// Kardinalitas himpunan: |S|
  static int cardinality(Set<String> s) => s.length;

  /// Cek Himpunan Kosong: S = ∅
  static bool isEmptySet(Set<String> s) => s.isEmpty;

  /// Notasi Pembentuk Himpunan: {x ∈ S | P(x)}
  static Set<T> setBuilderFilter<T>(Set<T> source, bool Function(T element) predicate) {
    return LinkedHashSet<T>.from(source.where(predicate));
  }

  /// Himpunan Bagian: A ⊆ B (setiap anggota A ada di B)
  static bool isSubset(Set<String> a, Set<String> b) => b.containsAll(a);

  /// Himpunan Bagian Sejati: A ⊂ B (A ⊆ B dan A ≠ B)
  static bool isProperSubset(Set<String> a, Set<String> b) =>
      b.containsAll(a) && a.length < b.length;

  /// Himpunan Sama: A = B (A ⊆ B dan B ⊆ A)
  static bool areEqualSets(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  /// Himpunan Ekuivalen: |A| = |B| (kardinalitas sama)
  static bool areEquivalentSets(Set<String> a, Set<String> b) =>
      a.length == b.length;

  /// Himpunan Saling Lepas: A ∩ B = ∅
  static bool areDisjoint(Set<String> a, Set<String> b) =>
      a.intersection(b).isEmpty;

  /// Gabungan (Union): A ∪ B
  static Set<String> setUnion(Set<String> a, Set<String> b) => a.union(b);

  /// Irisan (Intersection): A ∩ B
  static Set<String> setIntersection(Set<String> a, Set<String> b) =>
      a.intersection(b);

  /// Selisih (Difference): A \ B
  static Set<String> setDifference(Set<String> a, Set<String> b) =>
      a.difference(b);

  /// Beda Setangkup (Symmetric Difference): A ⊕ B = (A \ B) ∪ (B \ A)
  static Set<String> symmetricDifference(Set<String> a, Set<String> b) =>
      a.difference(b).union(b.difference(a));

  /// Persentase kecocokan himpunan (FR-2.3): (|S ∩ R| / |R|) * 100%
  static double calculateMatchPercentage(
    Set<String> pantrySet,
    Set<String> recipeSet,
  ) {
    if (recipeSet.isEmpty) return 100.0;
    final intersectionCount = pantrySet.intersection(recipeSet).length;
    return (intersectionCount / recipeSet.length) * 100.0;
  }

  // ===========================================================================
  // 3. PERAMPATAN OPERASI HIMPUNAN (GENERALIZED OPERATIONS)
  // ===========================================================================

  /// Perampatan Gabungan: ⋃_{i=1}^n R_i
  static Set<String> generalizedUnion(Iterable<Set<String>> sets) {
    final result = <String>{};
    for (final s in sets) {
      result.addAll(s);
    }
    return result;
  }

  /// Perampatan Irisan: ⋂_{i=1}^n R_i
  /// Jika koleksi kosong, mengembalikan himpunan kosong ∅.
  static Set<String> generalizedIntersection(Iterable<Set<String>> sets) {
    final list = sets.toList();
    if (list.isEmpty) return <String>{};
    Set<String> result = LinkedHashSet<String>.from(list.first);
    for (var i = 1; i < list.length; i++) {
      result = result.intersection(list[i]);
      if (result.isEmpty) break;
    }
    return result;
  }

  /// Mengelompokkan himpunan berdasarkan kelas ekuivalensi kardinalitas (|A| = |B|).
  static Map<int, List<String>> groupByEquivalence(
    Map<String, Set<String>> namedSets,
  ) {
    final grouped = SplayTreeMap<int, List<String>>();
    for (final entry in namedSets.entries) {
      final k = entry.value.length;
      grouped.putIfAbsent(k, () => <String>[]).add(entry.key);
    }
    return grouped;
  }

  /// Mendeteksi pasangan himpunan yang sama persis (A = B, duplikasi komposisi bahan).
  static List<(String, String)> findDuplicateSetPairs(
    Map<String, Set<String>> namedSets,
  ) {
    final entries = namedSets.entries.toList();
    final duplicates = <(String, String)>[];
    for (var i = 0; i < entries.length; i++) {
      for (var j = i + 1; j < entries.length; j++) {
        if (areEqualSets(entries[i].value, entries[j].value)) {
          duplicates.add((entries[i].key, entries[j].key));
        }
      }
    }
    return duplicates;
  }

  // ===========================================================================
  // 4. HIMPUNAN KUASA / POWER SET P(M)
  // ===========================================================================

  /// Kardinalitas teoritis Himpunan Kuasa: |P(M)| = 2^|M|
  static int powerSetCardinality(int elementCount) {
    if (elementCount < 0) return 0;
    return 1 << elementCount;
  }

  /// Membangkitkan seluruh anggota Himpunan Kuasa P(M) dengan Power Set Guard.
  /// Hasil diurutkan berdasarkan kardinalitas |P| (0 hingga |M|) agar rapi saat presentasi.
  static List<Set<T>> generatePowerSet<T>(Set<T> menuSet) {
    if (menuSet.length > hardMaxPowerSetItems) {
      throw ArgumentError(
        'Power Set Guard aktif: Kardinalitas |M| = ${menuSet.length} melebihi batas aman '
        '$hardMaxPowerSetItems item (2^$hardMaxPowerSetItems = ${1 << hardMaxPowerSetItems} kombinasi).',
      );
    }

    final elements = menuSet.toList();
    final n = elements.length;
    final total = 1 << n;
    final subsets = List<Set<T>>.generate(total, (mask) {
      final subset = <T>{};
      for (var bit = 0; bit < n; bit++) {
        if ((mask & (1 << bit)) != 0) {
          subset.add(elements[bit]);
        }
      }
      return subset;
    });

    subsets.sort((a, b) => a.length.compareTo(b.length));
    return subsets;
  }

  /// Menyaring anggota P(M) berdasarkan syarat kardinalitas paket: k_min <= |P| <= k_max (FR-4.2).
  static List<Set<T>> filterPowerSetByCardinality<T>(
    List<Set<T>> powerSet, {
    required int minCardinality,
    required int maxCardinality,
  }) {
    return powerSet
        .where((subset) =>
            subset.length >= minCardinality && subset.length <= maxCardinality)
        .toList();
  }

  // ===========================================================================
  // 5. OPERASI MULTISET (DART Map<String, int>)
  // ===========================================================================

  /// Membersihkan multiset agar hanya menyimpan elemen dengan multiplisitas m(x) > 0.
  static Map<String, int> sanitizeMultiset(Map<String, int> source) {
    final result = <String, int>{};
    for (final entry in source.entries) {
      final key = normalizeKey(entry.key);
      if (key.isNotEmpty && entry.value > 0) {
        result[key] = (result[key] ?? 0) + entry.value;
      }
    }
    return result;
  }

  /// Himpunan Dasar / Support dari Multiset: supp(M) = {x | m_M(x) > 0}
  static Set<String> supportSet(Map<String, int> multiset) {
    final result = <String>{};
    for (final entry in multiset.entries) {
      if (entry.value > 0) {
        result.add(entry.key);
      }
    }
    return result;
  }

  /// Kardinalitas variasi unik: |supp(M)|
  static int multisetUniqueCount(Map<String, int> multiset) =>
      supportSet(multiset).length;

  /// Total multiplisitas multiset: ∑_{x ∈ supp(M)} m(x)
  static int multisetTotalMultiplicity(Map<String, int> multiset) {
    var sum = 0;
    for (final qty in multiset.values) {
      if (qty > 0) sum += qty;
    }
    return sum;
  }

  /// Himpunan Bagian Multiset: A ⊆_m B ⟺ ∀x, m_A(x) <= m_B(x)
  static bool isSubMultiset(Map<String, int> a, Map<String, int> b) {
    for (final entry in a.entries) {
      if (entry.value <= 0) continue;
      final bQty = b[entry.key] ?? 0;
      if (entry.value > bQty) return false;
    }
    return true;
  }

  /// Kesamaan Multiset: A =_m B ⟺ A ⊆_m B dan B ⊆_m A
  static bool areEqualMultisets(Map<String, int> a, Map<String, int> b) =>
      isSubMultiset(a, b) && isSubMultiset(b, a);

  /// Irisan Multiset (PRD §7.2): m_{A ∩ B}(x) = min(m_A(x), m_B(x))
  static Map<String, int> multisetIntersection(
    Map<String, int> a,
    Map<String, int> b,
  ) {
    final result = <String, int>{};
    for (final entry in a.entries) {
      if (entry.value <= 0) continue;
      final bQty = b[entry.key] ?? 0;
      final minQty = math.min<int>(entry.value, bQty);
      if (minQty > 0) {
        result[entry.key] = minQty;
      }
    }
    return result;
  }

  /// Gabungan Multiset (PRD §7.2): m_{A ∪ B}(x) = max(m_A(x), m_B(x))
  static Map<String, int> multisetUnion(
    Map<String, int> a,
    Map<String, int> b,
  ) {
    final keys = <String>{...a.keys, ...b.keys};
    final result = <String, int>{};
    for (final key in keys) {
      final maxQty = math.max<int>(a[key] ?? 0, b[key] ?? 0);
      if (maxQty > 0) {
        result[key] = maxQty;
      }
    }
    return result;
  }

  /// Selisih Multiset (PRD §7.2): m_{A \ B}(x) = max(0, m_A(x) - m_B(x))
  /// Menjamin tidak pernah ada stok negatif (PRD §8 Metrik Keberhasilan #2).
  static Map<String, int> multisetDifference(
    Map<String, int> a,
    Map<String, int> b,
  ) {
    final result = <String, int>{};
    for (final entry in a.entries) {
      final remaining = math.max<int>(0, entry.value - (b[entry.key] ?? 0));
      if (remaining > 0) {
        result[entry.key] = remaining;
      }
    }
    return result;
  }

  /// Penjumlahan Multiset (PRD §7.2): m_{A + B}(x) = m_A(x) + m_B(x)
  static Map<String, int> multisetSum(
    Map<String, int> a,
    Map<String, int> b,
  ) {
    final keys = <String>{...a.keys, ...b.keys};
    final result = <String, int>{};
    for (final key in keys) {
      final total = math.max<int>(0, a[key] ?? 0) + math.max<int>(0, b[key] ?? 0);
      if (total > 0) {
        result[key] = total;
      }
    }
    return result;
  }

  /// Perampatan Penjumlahan Multiset (Alur 2 Meal Planner):
  /// T = R_1 +_m R_2 +_m ... +_m R_n
  static Map<String, int> generalizedMultisetSum(
    Iterable<Map<String, int>> multisets,
  ) {
    var accumulator = <String, int>{};
    for (final m in multisets) {
      accumulator = multisetSum(accumulator, m);
    }
    return accumulator;
  }

  // ===========================================================================
  // 6. EVALUASI RESEP & KOMPARASI RESEP TERINTEGRASI
  // ===========================================================================

  /// Mengevaluasi kecocokan satu resep terhadap Pantry Multiset S dan Himpunan Alergen A.
  static RecipeEvaluation evaluateRecipe({
    required String recipeId,
    required Map<String, int> pantryMultiset,
    required Map<String, int> recipeMultiset,
    required Set<String> allergenSet,
  }) {
    final sSet = supportSet(pantryMultiset);
    final rClean = sanitizeMultiset(recipeMultiset);
    final rSet = supportSet(rClean);

    final owned = setIntersection(sSet, rSet);
    final missingTypes = setDifference(rSet, sSet);
    final matchedAllergens = setIntersection(rSet, allergenSet);

    final usable = multisetIntersection(pantryMultiset, rClean);
    final shortage = multisetDifference(rClean, pantryMultiset);

    final typeSubset = isSubset(rSet, sSet);
    final multiSubset = isSubMultiset(rClean, pantryMultiset);

    final setPct = calculateMatchPercentage(sSet, rSet);
    final totalNeeded = multisetTotalMultiplicity(rClean);
    final totalUsable = multisetTotalMultiplicity(usable);
    final multiPct = totalNeeded == 0 ? 100.0 : (totalUsable / totalNeeded) * 100.0;

    final RecipeMatchStatus status;
    if (multiSubset && rSet.isNotEmpty) {
      status = RecipeMatchStatus.ready;
    } else if (owned.isEmpty) {
      status = RecipeMatchStatus.disjoint;
    } else {
      status = RecipeMatchStatus.partial;
    }

    return RecipeEvaluation(
      recipeId: recipeId,
      status: status,
      recipeSet: rSet,
      ownedSet: owned,
      missingTypeSet: missingTypes,
      matchedAllergens: matchedAllergens,
      usableMultiset: usable,
      shortageMultiset: shortage,
      setMatchPercentage: setPct,
      multisetMatchPercentage: multiPct,
      isTypeSubset: typeSubset,
      isMultisetSubset: multiSubset,
    );
  }

  /// Membandingkan dua resep secara menyeluruh menggunakan operasi himpunan & multiset.
  static RecipeComparisonResult compareTwoRecipes(
    Map<String, int> recipeA,
    Map<String, int> recipeB,
  ) {
    final setA = supportSet(recipeA);
    final setB = supportSet(recipeB);
    return RecipeComparisonResult(
      setA: setA,
      setB: setB,
      unionSet: setUnion(setA, setB),
      intersectionSet: setIntersection(setA, setB),
      onlyASet: setDifference(setA, setB),
      onlyBSet: setDifference(setB, setA),
      symmetricDiffSet: symmetricDifference(setA, setB),
      areEqualSets: areEqualSets(setA, setB),
      areEquivalentSets: areEquivalentSets(setA, setB),
      areDisjointSets: areDisjoint(setA, setB),
      areEqualMultisets: areEqualMultisets(recipeA, recipeB),
    );
  }
}
