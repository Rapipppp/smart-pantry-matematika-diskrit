import 'dart:collection';
import 'dart:convert';
import 'package:flutter/material.dart';

import '../core/math_engine.dart';
import '../data/sample_data.dart';
import '../models/pantry_models.dart';
import '../services/storage_service.dart';

/// State Management terpusat Smart Pantry & Generator Paket Menu.
/// Mengintegrasikan DiscreteMathEngine dengan persistensi lokal otomatis dan log akademik.
class PantryController extends ChangeNotifier {
  PantryController({this.enablePersistence = true});

  final bool enablePersistence;

  ThemeMode _themeMode = ThemeMode.light;
  int _activeTabIndex = 0;
  bool _isDesktopInspectorOpen = true;
  bool _isInitialized = false;

  /// Mode Presentasi Akademik (PRD v1.1 FR-5.1): MATI secara default agar
  /// antarmuka utama bersih dari simbol matematika (Zero-Math UI Policy).
  /// Jika diaktifkan, Math Inspector + panel "Lihat Logika Matematika" muncul.
  bool _isAcademicMode = false;

  // Modul 1: Pantry Multiset S
  Map<String, PantryItem> _pantry = {};
  String _selectedPantryCategory = 'Semua';
  String _pantrySearchQuery = '';

  // Modul 2: Resep, Alergen A, & Komparator Beda Setangkup
  List<Recipe> _recipes = [];
  Set<String> _allergens = {};
  bool _showAllergenBlockedRecipes = false;
  String? _compareRecipeAId;
  String? _compareRecipeBId;
  String? _inspectedRecipeId;

  // Modul 3: Meal Planner (Perampatan & Selisih Multiset)
  Set<String> _mealPlanRecipeIds = {};
  final Set<String> _checkedShoppingKeys = {};

  // Modul 4: Power Set Bundling P(M)
  List<CafeMenuItem> _cafeMenus = [];
  Set<String> _selectedCafeMenuIds = {};
  int _bundleMinK = 2;
  int _bundleMaxK = 3;
  int _bundleDiscountPercent = 15;
  double _lastPowerSetElapsedMs = 0.0;

  // Modul 5: Jejak Operasi Matematika Real-Time
  final List<MathTraceEntry> _traceHistory = [];

  // Getters dasar
  ThemeMode get themeMode => _themeMode;
  int get activeTabIndex => _activeTabIndex;
  bool get isDesktopInspectorOpen => _isDesktopInspectorOpen;
  bool get isInitialized => _isInitialized;
  bool get isAcademicMode => _isAcademicMode;

  Map<String, PantryItem> get pantryItems => UnmodifiableMapView(_pantry);
  String get selectedPantryCategory => _selectedPantryCategory;
  String get pantrySearchQuery => _pantrySearchQuery;

  List<Recipe> get recipes => UnmodifiableListView(_recipes);
  Set<String> get allergens => UnmodifiableSetView(_allergens);
  bool get showAllergenBlockedRecipes => _showAllergenBlockedRecipes;
  String? get compareRecipeAId => _compareRecipeAId;
  String? get compareRecipeBId => _compareRecipeBId;
  String? get inspectedRecipeId => _inspectedRecipeId;

  Set<String> get mealPlanRecipeIds => UnmodifiableSetView(_mealPlanRecipeIds);
  Set<String> get checkedShoppingKeys => UnmodifiableSetView(_checkedShoppingKeys);

  List<CafeMenuItem> get cafeMenus => UnmodifiableListView(_cafeMenus);
  Set<String> get selectedCafeMenuIds => UnmodifiableSetView(_selectedCafeMenuIds);
  int get bundleMinK => _bundleMinK;
  int get bundleMaxK => _bundleMaxK;
  int get bundleDiscountPercent => _bundleDiscountPercent;
  double get lastPowerSetElapsedMs => _lastPowerSetElapsedMs;
  List<MathTraceEntry> get traceHistory => UnmodifiableListView(_traceHistory);

  // ===========================================================================
  // REPRESENTASI HIMPUNAN & MULTISET AKTUAL
  // ===========================================================================

  /// Multiset S murni: `Map<String, int>`
  Map<String, int> get pantryMultiset => {
        for (final entry in _pantry.entries)
          if (entry.value.qty > 0) entry.key: entry.value.qty,
      };

  /// Himpunan dasar S_set = supp(S): `Set<String>`
  Set<String> get pantrySupportSet => DiscreteMathEngine.supportSet(pantryMultiset);

  /// Peta label tampilan seluruh elemen bahan di pantry & resep
  Map<String, String> get elementLabels {
    final labels = <String, String>{};
    for (final option in SampleData.commonAllergenOptions) {
      labels[option.key] = option.value;
    }
    for (final r in _recipes) {
      for (final ing in r.ingredients.values) {
        labels[ing.key] = ing.name;
      }
    }
    for (final p in _pantry.values) {
      labels[p.key] = p.name;
    }
    return labels;
  }

  /// Peta satuan bahan untuk daftar belanja & tampilan
  Map<String, String> get elementUnits {
    final units = <String, String>{};
    for (final r in _recipes) {
      for (final ing in r.ingredients.values) {
        units[ing.key] = ing.unit;
      }
    }
    for (final p in _pantry.values) {
      units[p.key] = p.unit;
    }
    return units;
  }

  /// Kardinalitas |S| (jumlah jenis bahan unik)
  int get pantryUniqueCardinality => DiscreteMathEngine.cardinality(pantrySupportSet);

  /// Total kuantitas multiset ∑ m_S(x)
  int get pantryTotalMultiplicity =>
      DiscreteMathEngine.multisetTotalMultiplicity(pantryMultiset);

  /// Apakah pantry merupakan Himpunan Kosong (∅)
  bool get isPantryEmptySet => DiscreteMathEngine.isEmptySet(pantrySupportSet);

  /// Filter Notasi Pembentuk Himpunan: S_K = {x ∈ S | kategori(x) = K}
  Set<String> get categoryFilteredPantrySet {
    if (_selectedPantryCategory == 'Semua') return pantrySupportSet;
    return DiscreteMathEngine.setBuilderFilter<String>(
      pantrySupportSet,
      (key) => _pantry[key]?.category == _selectedPantryCategory,
    );
  }

  List<PantryItem> get visiblePantryItems {
    final allowedKeys = categoryFilteredPantrySet;
    final q = _pantrySearchQuery.trim().toLowerCase();
    final items = _pantry.values.where((item) {
      if (item.qty <= 0 || !allowedKeys.contains(item.key)) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.key.contains(q);
    }).toList();
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  // ===========================================================================
  // INISIALISASI & PERSISTENSI OTOMATIS
  // ===========================================================================

  Future<void> initialize() async {
    if (enablePersistence) {
      final raw = await StorageService.loadStateJson();
      if (raw != null && raw.trim().isNotEmpty) {
        try {
          _importFromJsonMap(jsonDecode(raw) as Map<String, dynamic>);
          _isInitialized = true;
          _ensureDefaultComparisonIds();
          _recordTrace(
            title: 'Data Lokal Dimuat',
            conceptTag: 'Persistensi Multiset S',
            formula: '|S| = $pantryUniqueCardinality, ∑m(x) = $pantryTotalMultiplicity',
            detail: 'Status inventaris dan resep dipulihkan dari penyimpanan lokal.',
          );
          notifyListeners();
          return;
        } catch (_) {
          // Fallback ke sample data jika JSON korup
        }
      }
    }
    loadSampleData(silent: true);
    _isInitialized = true;
    notifyListeners();
  }

  void loadSampleData({bool silent = false}) {
    _pantry = Map<String, PantryItem>.from(SampleData.initialPantry());
    _allergens = Set<String>.from(SampleData.initialAllergens());
    _recipes = List<Recipe>.from(SampleData.initialRecipes());
    _mealPlanRecipeIds = Set<String>.from(SampleData.initialMealPlanSelection());
    _checkedShoppingKeys.clear();
    _cafeMenus = List<CafeMenuItem>.from(SampleData.initialCafeMenus());
    _selectedCafeMenuIds = Set<String>.from(SampleData.initialSelectedMenuIds());
    _bundleMinK = 2;
    _bundleMaxK = 3;
    _bundleDiscountPercent = 15;
    _selectedPantryCategory = 'Semua';
    _pantrySearchQuery = '';
    _ensureDefaultComparisonIds();
    _recomputePowerSetTiming();

    _recordTrace(
      title: 'Muat Data Contoh Akademik',
      conceptTag: 'Inisialisasi Semesta',
      formula: '|S| = $pantryUniqueCardinality, |R| = ${_recipes.length}, |A| = ${_allergens.length}',
      detail: 'Dataset contoh dimuat lengkap untuk demo Himpunan, Multiset, dan Power Set.',
    );

    if (!silent) {
      _persistState();
      notifyListeners();
    } else {
      _persistState();
    }
  }

  void _ensureDefaultComparisonIds() {
    if (_recipes.isEmpty) {
      _compareRecipeAId = null;
      _compareRecipeBId = null;
      _inspectedRecipeId = null;
      return;
    }
    if (_compareRecipeAId == null || !_recipes.any((r) => r.id == _compareRecipeAId)) {
      _compareRecipeAId = _recipes.first.id;
    }
    if (_compareRecipeBId == null || !_recipes.any((r) => r.id == _compareRecipeBId)) {
      _compareRecipeBId = _recipes.length > 1 ? _recipes[2 % _recipes.length].id : _recipes.first.id;
    }
    if (_inspectedRecipeId == null || !_recipes.any((r) => r.id == _inspectedRecipeId)) {
      _inspectedRecipeId = _recipes.first.id;
    }
  }

  /// Mengekspor keseluruhan state ke skema JSON PRD §7.1.
  Map<String, dynamic> exportToPrdJson() {
    return {
      'pantryMultiset': {
        for (final entry in _pantry.entries)
          if (entry.value.qty > 0) entry.key: entry.value.toJson(),
      },
      'allergensSet': _allergens.toList()..sort(),
      'recipes': _recipes.map((r) => r.toJson()).toList(),
      'mealPlanRecipeIds': _mealPlanRecipeIds.toList(),
      'cafeMenus': _cafeMenus.map((m) => m.toJson()).toList(),
      'selectedCafeMenuIds': _selectedCafeMenuIds.toList(),
      'bundleConfig': {
        'minK': _bundleMinK,
        'maxK': _bundleMaxK,
        'discountPercent': _bundleDiscountPercent,
      },
      'themeMode': _themeMode == ThemeMode.dark ? 'dark' : 'light',
      'academicMode': _isAcademicMode,
    };
  }

  void _importFromJsonMap(Map<String, dynamic> data) {
    final rawPantry = (data['pantryMultiset'] as Map<String, dynamic>?) ?? {};
    _pantry = {};
    for (final entry in rawPantry.entries) {
      final norm = DiscreteMathEngine.normalizeKey(entry.key);
      if (norm.isNotEmpty && entry.value is Map<String, dynamic>) {
        final item = PantryItem.fromJson(norm, entry.value as Map<String, dynamic>);
        if (item.qty > 0) {
          _pantry[norm] = item;
        }
      }
    }

    final rawAllergens = (data['allergensSet'] as List<dynamic>?) ?? [];
    _allergens = {
      for (final a in rawAllergens)
        if (DiscreteMathEngine.normalizeKey(a.toString()).isNotEmpty)
          DiscreteMathEngine.normalizeKey(a.toString()),
    };

    final rawRecipes = (data['recipes'] as List<dynamic>?) ?? [];
    _recipes = [
      for (final r in rawRecipes)
        if (r is Map<String, dynamic>) Recipe.fromJson(r),
    ];

    final validRecipeIds = _recipes.map((r) => r.id).toSet();
    final rawMealPlan = (data['mealPlanRecipeIds'] as List<dynamic>?) ?? [];
    _mealPlanRecipeIds = {
      for (final id in rawMealPlan)
        if (validRecipeIds.contains(id.toString())) id.toString(),
    };

    final rawMenus = (data['cafeMenus'] as List<dynamic>?) ?? [];
    _cafeMenus = rawMenus.isNotEmpty
        ? [
            for (final m in rawMenus)
              if (m is Map<String, dynamic>) CafeMenuItem.fromJson(m),
          ]
        : List<CafeMenuItem>.from(SampleData.initialCafeMenus());

    final validMenuIds = _cafeMenus.map((m) => m.id).toSet();
    final rawSelectedMenus = (data['selectedCafeMenuIds'] as List<dynamic>?) ?? [];
    _selectedCafeMenuIds = {
      for (final id in rawSelectedMenus)
        if (validMenuIds.contains(id.toString())) id.toString(),
    };
    if (_selectedCafeMenuIds.length > DiscreteMathEngine.uiMaxPowerSetItems) {
      _selectedCafeMenuIds =
          _selectedCafeMenuIds.take(DiscreteMathEngine.uiMaxPowerSetItems).toSet();
    }

    final bundleCfg = (data['bundleConfig'] as Map<String, dynamic>?) ?? {};
    _bundleMinK = (bundleCfg['minK'] as num?)?.toInt() ?? 2;
    _bundleMaxK = (bundleCfg['maxK'] as num?)?.toInt() ?? 3;
    _bundleDiscountPercent = (bundleCfg['discountPercent'] as num?)?.toInt() ?? 15;
    _clampBundleRange();

    final rawTheme = data['themeMode'] as String?;
    _themeMode = rawTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
    _isAcademicMode = data['academicMode'] == true;
    _recomputePowerSetTiming();
  }

  Future<void> _persistState() async {
    if (!enablePersistence) return;
    final encoded = jsonEncode(exportToPrdJson());
    await StorageService.saveStateJson(encoded);
  }

  void _recordTrace({
    required String title,
    required String conceptTag,
    required String formula,
    required String detail,
  }) {
    _traceHistory.insert(
      0,
      MathTraceEntry(
        title: title,
        conceptTag: conceptTag,
        formula: formula,
        detail: detail,
        timestamp: DateTime.now(),
      ),
    );
    if (_traceHistory.length > 25) {
      _traceHistory.removeLast();
    }
  }

  // ===========================================================================
  // UI & NAVIGASI CONTROLS
  // ===========================================================================

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _persistState();
    notifyListeners();
  }

  void toggleDesktopInspector() {
    _isDesktopInspectorOpen = !_isDesktopInspectorOpen;
    notifyListeners();
  }

  /// Sakelar "Mode Akademik" (PRD v1.1 Modul 5 — opt-in toggle).
  void setAcademicMode(bool enabled) {
    if (_isAcademicMode == enabled) return;
    _isAcademicMode = enabled;
    if (enabled) {
      // Saat mode akademik dinyalakan, Math Inspector langsung tampil di desktop.
      _isDesktopInspectorOpen = true;
    }
    _persistState();
    notifyListeners();
  }

  void toggleAcademicMode() => setAcademicMode(!_isAcademicMode);

  void setSelectedPantryCategory(String category) {
    _selectedPantryCategory = category;
    notifyListeners();
  }

  void setPantrySearchQuery(String query) {
    _pantrySearchQuery = query;
    notifyListeners();
  }

  void setInspectedRecipe(String recipeId) {
    _inspectedRecipeId = recipeId;
    notifyListeners();
  }

  // ===========================================================================
  // MODUL 1: CRUD INVENTARIS PANTRY MULTISET (FR-1.1, FR-1.2, FR-1.3)
  // ===========================================================================

  /// Menambah bahan baru atau menggabungkan kuantitas jika nama sudah ada (FR-1.2).
  /// Mengembalikan `true` jika digabungkan dengan stok lama (operasi Penjumlahan Multiset).
  bool addOrMergePantryItem({
    required String rawName,
    required int qty,
    required String unit,
    required String category,
  }) {
    final key = DiscreteMathEngine.normalizeKey(rawName);
    if (key.isEmpty || qty <= 0) return false;

    final cleanName = rawName.trim();
    final existing = _pantry[key];
    final wasMerged = existing != null && existing.qty > 0;

    if (wasMerged) {
      final updatedQty = existing.qty + qty;
      _pantry[key] = existing.copyWith(
        qty: updatedQty,
        unit: unit,
        category: category,
      );
      _recordTrace(
        title: 'Penggabungan Elemen Duplikat (${existing.name})',
        conceptTag: 'Penjumlahan Multiset (FR-1.2)',
        formula: 'm_{S + Δ}($key) = ${existing.qty} + $qty = $updatedQty $unit',
        detail: 'Kunci Set bersifat unik (case-insensitive); multiplisitas dijumlahkan.',
      );
    } else {
      _pantry[key] = PantryItem(
        key: key,
        name: cleanName,
        qty: qty,
        unit: unit,
        category: category,
      );
      _recordTrace(
        title: 'Tambah Elemen Baru ($cleanName)',
        conceptTag: 'Ekspansi Himpunan S',
        formula: 'S_baru = S ∪ {$cleanName}, m($key) = $qty $unit',
        detail: 'Kardinalitas jenis bahan menjadi |S| = $pantryUniqueCardinality.',
      );
    }

    _persistState();
    notifyListeners();
    return wasMerged;
  }

  /// Mengubah data lengkap item pantry (edit langsung).
  void updatePantryItem({
    required String oldKey,
    required String newRawName,
    required int newQty,
    required String newUnit,
    required String newCategory,
  }) {
    final newKey = DiscreteMathEngine.normalizeKey(newRawName);
    if (newKey.isEmpty) return;

    _pantry.remove(oldKey);
    if (newQty > 0) {
      final existingTarget = _pantry[newKey];
      final mergedQty = (existingTarget != null && newKey != oldKey)
          ? existingTarget.qty + newQty
          : newQty;
      _pantry[newKey] = PantryItem(
        key: newKey,
        name: newRawName.trim(),
        qty: mergedQty,
        unit: newUnit,
        category: newCategory,
      );
    }

    _recordTrace(
      title: 'Pembaruan Bahan (${newRawName.trim()})',
      conceptTag: 'Mutasi Multiset S',
      formula: newQty > 0 ? 'm_S($newKey) = ${_pantry[newKey]?.qty} $newUnit' : 'S \\ {$oldKey}',
      detail: 'Kardinalitas saat ini |S| = $pantryUniqueCardinality.',
    );

    _persistState();
    notifyListeners();
  }

  /// Mengubah multiplisitas secara inkremental (+delta atau -delta) dengan proteksi >= 0.
  void adjustPantryQuantity(String key, int delta) {
    final existing = _pantry[key];
    if (existing == null) return;
    final nextQty = existing.qty + delta;

    if (nextQty <= 0) {
      _pantry.remove(key);
      _recordTrace(
        title: 'Stok Habis (${existing.name})',
        conceptTag: 'Selisih Multiset',
        formula: 'm_S($key) = max(0, ${existing.qty} - ${delta.abs()}) = 0 → dihapus dari supp(S)',
        detail: isPantryEmptySet
            ? 'Seluruh stok habis: Pantry kini Himpunan Kosong (S = ∅).'
            : 'Sisa variasi bahan unik |S| = $pantryUniqueCardinality.',
      );
    } else {
      _pantry[key] = existing.copyWith(qty: nextQty);
      final op = delta >= 0 ? '+' : '-';
      _recordTrace(
        title: 'Penyesuaian Kuantitas (${existing.name})',
        conceptTag: delta >= 0 ? 'Penjumlahan Multiset' : 'Selisih Multiset',
        formula: 'm_S($key) = ${existing.qty} $op ${delta.abs()} = $nextQty ${existing.unit}',
        detail: 'Total item multiset ∑m(x) = $pantryTotalMultiplicity.',
      );
    }

    _persistState();
    notifyListeners();
  }

  void removePantryItem(String key) {
    final removed = _pantry.remove(key);
    if (removed == null) return;
    _recordTrace(
      title: 'Hapus Bahan (${removed.name})',
      conceptTag: 'Selisih Himpunan',
      formula: 'S_baru = S \\ {${removed.name}}',
      detail: isPantryEmptySet
          ? 'Pantry sekarang menjadi Himpunan Kosong (S = ∅, |S| = 0).'
          : 'Kardinalitas baru |S| = $pantryUniqueCardinality.',
    );
    _persistState();
    notifyListeners();
  }

  /// Mengosongkan pantry untuk mendemonstrasikan kondisi Himpunan Kosong S = ∅ (FR-1.3).
  Map<String, PantryItem> clearAllPantry() {
    final backup = Map<String, PantryItem>.from(_pantry);
    _pantry.clear();
    _recordTrace(
      title: 'Pengosongan Pantry Total',
      conceptTag: 'Himpunan Kosong (∅)',
      formula: 'S = ∅, |S| = 0, ∑m(x) = 0',
      detail: 'Seluruh resep kini menjadi Saling Lepas terhadap Pantry (S ∩ R_i = ∅).',
    );
    _persistState();
    notifyListeners();
    return backup;
  }

  void restorePantrySnapshot(Map<String, PantryItem> snapshot, {String reason = 'Undo'}) {
    _pantry = Map<String, PantryItem>.from(snapshot);
    _recordTrace(
      title: 'Pemulihan Stok ($reason)',
      conceptTag: 'Restorasi Multiset S',
      formula: '|S| = $pantryUniqueCardinality, ∑m(x) = $pantryTotalMultiplicity',
      detail: 'Keadaan Multiset S dikembalikan ke snapshot sebelumnya.',
    );
    _persistState();
    notifyListeners();
  }

  // ===========================================================================
  // MODUL 2: RESEP, ALERGEN, MASAK, & KOMPARASI BEDA SETANGKUP
  // ===========================================================================

  void toggleAllergen(String rawAllergen) {
    final key = DiscreteMathEngine.normalizeKey(rawAllergen);
    if (key.isEmpty) return;
    final added = !_allergens.contains(key);
    if (added) {
      _allergens.add(key);
    } else {
      _allergens.remove(key);
    }

    final label = DiscreteMathEngine.formatElementLabel(key, elementLabels);
    _recordTrace(
      title: added ? 'Tambah Pantangan Alergen ($label)' : 'Hapus Alergen ($label)',
      conceptTag: 'Filter Saling Lepas (R ∩ A = ∅)',
      formula: 'A = ${DiscreteMathEngine.formatSetNotation(_allergens, labels: elementLabels)}',
      detail: 'Hanya menampilkan resep dengan irisan kosong terhadap A.',
    );
    _persistState();
    notifyListeners();
  }

  void setShowAllergenBlockedRecipes(bool value) {
    _showAllergenBlockedRecipes = value;
    notifyListeners();
  }

  void setCompareRecipes({String? recipeAId, String? recipeBId}) {
    if (recipeAId != null) _compareRecipeAId = recipeAId;
    if (recipeBId != null) _compareRecipeBId = recipeBId;
    notifyListeners();
  }

  RecipeEvaluation evaluateRecipe(Recipe recipe) {
    return DiscreteMathEngine.evaluateRecipe(
      recipeId: recipe.id,
      pantryMultiset: pantryMultiset,
      recipeMultiset: recipe.multiset,
      allergenSet: _allergens,
    );
  }

  /// Daftar resep yang lolos filter alergen (R ∩ A = ∅), atau semua jika toggle inspeksi aktif.
  List<(Recipe, RecipeEvaluation)> get evaluatedRecipes {
    final list = <(Recipe, RecipeEvaluation)>[];
    for (final r in _recipes) {
      final eval = evaluateRecipe(r);
      if (!_showAllergenBlockedRecipes && !eval.isAllergenSafe) continue;
      list.add((r, eval));
    }
    return list;
  }

  /// Jumlah resep yang disembunyikan oleh filter alergen (R ∩ A ≠ ∅).
  int get allergenBlockedCount =>
      _recipes.where((r) => !evaluateRecipe(r).isAllergenSafe).length;

  /// Pasangan resep dengan himpunan bahan identik (A = B).
  List<(Recipe, Recipe)> get duplicateRecipeSetPairs {
    final map = {for (final r in _recipes) r.id: r.ingredientSet};
    final pairs = DiscreteMathEngine.findDuplicateSetPairs(map);
    final byId = {for (final r in _recipes) r.id: r};
    return [
      for (final p in pairs)
        if (byId[p.$1] != null && byId[p.$2] != null) (byId[p.$1]!, byId[p.$2]!),
    ];
  }

  /// Kelas ekuivalensi kardinalitas resep (|A| = |B|).
  Map<int, List<Recipe>> get recipeEquivalenceClasses {
    final byId = {for (final r in _recipes) r.id: r};
    final raw = DiscreteMathEngine.groupByEquivalence({
      for (final r in _recipes) r.id: r.ingredientSet,
    });
    return {
      for (final entry in raw.entries)
        entry.key: [
          for (final id in entry.value)
            if (byId[id] != null) byId[id]!,
        ],
    };
  }

  /// Alur 1 Langkah 4-5: Eksekusi "Masak Sekarang" menggunakan Selisih Multiset S_baru = S \_m R.
  /// Mengembalikan snapshot sebelumnya untuk fitur Undo.
  Map<String, PantryItem>? cookRecipeNow(Recipe recipe) {
    final eval = evaluateRecipe(recipe);
    if (!eval.isMultisetSubset) return null;

    final snapshot = Map<String, PantryItem>.from(_pantry);
    final beforeNotation = DiscreteMathEngine.formatMultisetNotation(
      DiscreteMathEngine.multisetIntersection(pantryMultiset, recipe.multiset),
      labels: elementLabels,
    );
    final diffMultiset = DiscreteMathEngine.multisetDifference(
      pantryMultiset,
      recipe.multiset,
    );

    final updatedPantry = <String, PantryItem>{};
    for (final entry in diffMultiset.entries) {
      final oldItem = _pantry[entry.key];
      if (oldItem != null && entry.value > 0) {
        updatedPantry[entry.key] = oldItem.copyWith(qty: entry.value);
      }
    }
    _pantry = updatedPantry;
    _inspectedRecipeId = recipe.id;

    final recipeNotation = DiscreteMathEngine.formatMultisetNotation(
      recipe.multiset,
      labels: elementLabels,
    );
    _recordTrace(
      title: 'Masak ${recipe.name}',
      conceptTag: 'Selisih Multiset (S \\_m R)',
      formula: 'S_baru = S \\_m $recipeNotation',
      detail: 'Stok awal terpakai $beforeNotation dikurangi takaran resep secara presisi.',
    );

    _persistState();
    notifyListeners();
    return snapshot;
  }

  /// Tambah atau perbarui resep (FR-2.1).
  void upsertRecipe(Recipe recipe) {
    final idx = _recipes.indexWhere((r) => r.id == recipe.id);
    final isUpdate = idx >= 0;
    if (isUpdate) {
      _recipes[idx] = recipe;
    } else {
      _recipes.insert(0, recipe);
    }
    _inspectedRecipeId = recipe.id;
    _ensureDefaultComparisonIds();

    _recordTrace(
      title: isUpdate ? 'Edit Resep (${recipe.name})' : 'Resep Baru (${recipe.name})',
      conceptTag: 'Definisi Himpunan Resep R',
      formula:
          'R = ${DiscreteMathEngine.formatMultisetNotation(recipe.multiset, labels: elementLabels)} (|R| = ${recipe.ingredientSet.length})',
      detail: 'Resep disimpan dan dievaluasi otomatis terhadap Multiset S serta Alergen A.',
    );
    _persistState();
    notifyListeners();
  }

  void deleteRecipe(String recipeId) {
    final idx = _recipes.indexWhere((r) => r.id == recipeId);
    if (idx < 0) return;
    final removed = _recipes.removeAt(idx);
    _mealPlanRecipeIds.remove(recipeId);
    _ensureDefaultComparisonIds();

    _recordTrace(
      title: 'Hapus Resep (${removed.name})',
      conceptTag: 'Manajemen Koleksi Resep',
      formula: 'R_koleksi \\ {${removed.name}}',
      detail: 'Total koleksi resep saat ini: ${_recipes.length}.',
    );
    _persistState();
    notifyListeners();
  }

  // ===========================================================================
  // MODUL 3: MEAL PLANNER & GENERATOR DAFTAR BELANJA (PERAMPATAN & SELISIH)
  // ===========================================================================

  List<Recipe> get selectedMealPlanRecipes =>
      _recipes.where((r) => _mealPlanRecipeIds.contains(r.id)).toList();

  void toggleMealPlanRecipe(String recipeId) {
    if (_mealPlanRecipeIds.contains(recipeId)) {
      _mealPlanRecipeIds.remove(recipeId);
    } else {
      _mealPlanRecipeIds.add(recipeId);
    }
    _checkedShoppingKeys.clear();
    _persistState();
    notifyListeners();
  }

  void clearMealPlanSelection() {
    _mealPlanRecipeIds.clear();
    _checkedShoppingKeys.clear();
    _persistState();
    notifyListeners();
  }

  /// Bahan Pokok Wajib: Perampatan Irisan ⋂_{i=1}^n R_i (FR-3.2)
  Set<String> get mealPlanCoreIntersection => DiscreteMathEngine.generalizedIntersection(
        selectedMealPlanRecipes.map((r) => r.ingredientSet),
      );

  /// Total Variasi Bahan: Perampatan Gabungan ⋃_{i=1}^n R_i (FR-3.2)
  Set<String> get mealPlanTotalUnion => DiscreteMathEngine.generalizedUnion(
        selectedMealPlanRecipes.map((r) => r.ingredientSet),
      );

  /// Total Kebutuhan Multiset: T = R_1 +_m R_2 +_m ... +_m R_n (Alur 2.2)
  Map<String, int> get mealPlanDemandMultiset =>
      DiscreteMathEngine.generalizedMultisetSum(
        selectedMealPlanRecipes.map((r) => r.multiset),
      );

  /// Kekurangan Daftar Belanja Eksak: Belanja = T \_m S (Alur 2.3 & FR-3.3)
  Map<String, int> get mealPlanShoppingMultiset =>
      DiscreteMathEngine.multisetDifference(
        mealPlanDemandMultiset,
        pantryMultiset,
      );

  void toggleShoppingItemChecked(String key) {
    if (_checkedShoppingKeys.contains(key)) {
      _checkedShoppingKeys.remove(key);
    } else {
      _checkedShoppingKeys.add(key);
    }
    notifyListeners();
  }

  /// Alur 2 Langkah 4: Eksekusi "Selesai Belanja" -> S_baru = S +_m Belanja.
  /// Jika ada item yang dicentang sebagian, dapat memilih beli yang dicentang atau seluruh kekurangan.
  Map<String, PantryItem>? completeShopping({bool onlyChecked = false}) {
    final shopping = mealPlanShoppingMultiset;
    if (shopping.isEmpty) return null;

    final toBuy = <String, int>{};
    for (final entry in shopping.entries) {
      if (!onlyChecked || _checkedShoppingKeys.contains(entry.key)) {
        toBuy[entry.key] = entry.value;
      }
    }
    if (toBuy.isEmpty) return null;

    final snapshot = Map<String, PantryItem>.from(_pantry);
    final summed = DiscreteMathEngine.multisetSum(pantryMultiset, toBuy);

    final labels = elementLabels;
    final units = elementUnits;
    for (final entry in summed.entries) {
      final existing = _pantry[entry.key];
      if (existing != null) {
        _pantry[entry.key] = existing.copyWith(qty: entry.value);
      } else {
        _pantry[entry.key] = PantryItem(
          key: entry.key,
          name: DiscreteMathEngine.formatElementLabel(entry.key, labels),
          qty: entry.value,
          unit: units[entry.key] ?? 'buah',
          category: _inferCategoryForIngredient(entry.key),
        );
      }
    }
    _checkedShoppingKeys.removeAll(toBuy.keys);

    _recordTrace(
      title: 'Selesai Belanja Meal Plan (${toBuy.length} jenis bahan)',
      conceptTag: 'Penjumlahan Multiset (S +_m Belanja)',
      formula:
          'S_baru = S +_m ${DiscreteMathEngine.formatMultisetNotation(toBuy, labels: labels, maxPreview: 4)}',
      detail: 'Seluruh bahan belanja otomatis digabungkan ke stok Pantry.',
    );

    _persistState();
    notifyListeners();
    return snapshot;
  }

  String _inferCategoryForIngredient(String key) {
    if (key.contains('ayam') ||
        key.contains('telur') ||
        key.contains('udang') ||
        key.contains('ikan') ||
        key.contains('daging')) {
      return IngredientCategories.protein;
    }
    if (key.contains('tepung') ||
        key.contains('nasi') ||
        key.contains('mie') ||
        key.contains('roti')) {
      return IngredientCategories.karbohidrat;
    }
    if (key.contains('susu') ||
        key.contains('keju') ||
        key.contains('mentega') ||
        key.contains('yogurt')) {
      return IngredientCategories.susuOlahan;
    }
    if (key.contains('sawi') ||
        key.contains('selada') ||
        key.contains('tomat') ||
        key.contains('timun') ||
        key.contains('mangga')) {
      return IngredientCategories.sayuranBuah;
    }
    if (key.contains('bawang') ||
        key.contains('kecap') ||
        key.contains('gula') ||
        key.contains('minyak') ||
        key.contains('kacang')) {
      return IngredientCategories.bumbuRempah;
    }
    return IngredientCategories.minumanLainnya;
  }

  // ===========================================================================
  // MODUL 4: GENERATOR PAKET PROMO MENU (POWER SET P(M))
  // ===========================================================================

  List<CafeMenuItem> get selectedCafeMenus =>
      _cafeMenus.where((m) => _selectedCafeMenuIds.contains(m.id)).toList();

  /// Mengembalikan `false` jika ditolak oleh Power Set Guard (maks 10 menu, FR-4.1).
  bool toggleCafeMenuSelection(String menuId) {
    if (_selectedCafeMenuIds.contains(menuId)) {
      _selectedCafeMenuIds.remove(menuId);
      _clampBundleRange();
      _recomputePowerSetTiming();
      _persistState();
      notifyListeners();
      return true;
    }
    if (_selectedCafeMenuIds.length >= DiscreteMathEngine.uiMaxPowerSetItems) {
      return false;
    }
    _selectedCafeMenuIds.add(menuId);
    _clampBundleRange();
    _recomputePowerSetTiming();

    _recordTrace(
      title: 'Perubahan Himpunan Menu M',
      conceptTag: 'Himpunan Kuasa P(M)',
      formula: '|M| = ${_selectedCafeMenuIds.length} ⇒ |P(M)| = 2^${_selectedCafeMenuIds.length} = $totalPowerSetCount',
      detail: 'Waktu bangkit seluruh himpunan bagian: ${_lastPowerSetElapsedMs.toStringAsFixed(2)} ms.',
    );

    _persistState();
    notifyListeners();
    return true;
  }

  void addCafeMenuItem({
    required String name,
    required String category,
    required int price,
  }) {
    final id = 'menu_${DateTime.now().millisecondsSinceEpoch}';
    final item = CafeMenuItem(
      id: id,
      name: name.trim(),
      category: category,
      price: price,
    );
    _cafeMenus.add(item);
    if (_selectedCafeMenuIds.length < DiscreteMathEngine.uiMaxPowerSetItems) {
      _selectedCafeMenuIds.add(id);
      _clampBundleRange();
    }
    _recomputePowerSetTiming();
    _persistState();
    notifyListeners();
  }

  void deleteCafeMenuItem(String id) {
    _cafeMenus.removeWhere((m) => m.id == id);
    _selectedCafeMenuIds.remove(id);
    _clampBundleRange();
    _recomputePowerSetTiming();
    _persistState();
    notifyListeners();
  }

  void setBundleCardinalityRange(int minK, int maxK) {
    _bundleMinK = minK;
    _bundleMaxK = maxK;
    _clampBundleRange();
    _persistState();
    notifyListeners();
  }

  void setBundleDiscountPercent(int percent) {
    _bundleDiscountPercent = percent.clamp(0, 70);
    _persistState();
    notifyListeners();
  }

  void _clampBundleRange() {
    final maxPossible = _selectedCafeMenuIds.isEmpty ? 1 : _selectedCafeMenuIds.length;
    _bundleMinK = _bundleMinK.clamp(1, maxPossible);
    _bundleMaxK = _bundleMaxK.clamp(_bundleMinK, maxPossible);
  }

  void _recomputePowerSetTiming() {
    final sw = Stopwatch()..start();
    final setIds = LinkedHashSet<String>.from(_selectedCafeMenuIds);
    DiscreteMathEngine.generatePowerSet<String>(setIds);
    sw.stop();
    _lastPowerSetElapsedMs = sw.elapsedMicroseconds / 1000.0;
  }

  /// Kardinalitas Himpunan Kuasa penuh |P(M)| = 2^|M|
  int get totalPowerSetCount =>
      DiscreteMathEngine.powerSetCardinality(_selectedCafeMenuIds.length);

  /// Seluruh anggota P(M) (termasuk ∅)
  List<Set<String>> get fullPowerSet {
    final orderedIds = LinkedHashSet<String>.from(
      selectedCafeMenus.map((m) => m.id),
    );
    return DiscreteMathEngine.generatePowerSet<String>(orderedIds);
  }

  /// Daftar paket bundling promo yang memenuhi syarat k_min <= |P| <= k_max (FR-4.2 & FR-4.3).
  List<BundlePackage> get generatedBundlePackages {
    if (_selectedCafeMenuIds.isEmpty) return const [];
    final byId = {for (final m in _cafeMenus) m.id: m};
    final filtered = DiscreteMathEngine.filterPowerSetByCardinality(
      fullPowerSet,
      minCardinality: _bundleMinK,
      maxCardinality: _bundleMaxK,
    );

    final bundles = <BundlePackage>[];
    for (var i = 0; i < filtered.length; i++) {
      final subset = filtered[i];
      final items = [
        for (final id in subset)
          if (byId[id] != null) byId[id]!,
      ];
      final normal = items.fold<int>(0, (acc, item) => acc + item.price);
      final discAmount = ((normal * _bundleDiscountPercent) / 100).round();
      final promo = normal - discAmount;
      bundles.add(
        BundlePackage(
          code: 'PKT-${(i + 1).toString().padLeft(2, '0')}',
          items: items,
          normalPrice: normal,
          discountPercent: _bundleDiscountPercent,
          discountAmount: discAmount,
          promoPrice: promo,
        ),
      );
    }
    return bundles;
  }
}
