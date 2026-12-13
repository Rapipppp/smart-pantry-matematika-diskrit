import 'package:flutter/material.dart';
import '../core/math_engine.dart';

/// Kategori bahan dapur untuk Notasi Pembentuk Himpunan:
/// S_K = {x ∈ S | kategori(x) = K}
class IngredientCategories {
  IngredientCategories._();

  static const String protein = 'Protein';
  static const String karbohidrat = 'Karbohidrat';
  static const String sayuranBuah = 'Sayuran & Buah';
  static const String susuOlahan = 'Susu & Olahan';
  static const String bumbuRempah = 'Bumbu & Rempah';
  static const String minumanLainnya = 'Minuman & Lainnya';

  static const List<String> all = [
    protein,
    karbohidrat,
    sayuranBuah,
    susuOlahan,
    bumbuRempah,
    minumanLainnya,
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case protein:
        return Icons.egg_alt_rounded;
      case karbohidrat:
        return Icons.bakery_dining_rounded;
      case sayuranBuah:
        return Icons.eco_rounded;
      case susuOlahan:
        return Icons.local_drink_rounded;
      case bumbuRempah:
        return Icons.spa_rounded;
      default:
        return Icons.kitchen_rounded;
    }
  }
}

/// Daftar satuan umum untuk form input cepat.
class CommonUnits {
  CommonUnits._();

  static const List<String> all = [
    'butir',
    'gram',
    'ml',
    'porsi',
    'siung',
    'buah',
    'lembar',
    'sdm',
    'bungkus',
    'potong',
  ];
}

/// Elemen pada Pantry Multiset S (PRD §5 Modul 1 & §7.1 JSON Schema).
@immutable
class PantryItem {
  const PantryItem({
    required this.key,
    required this.name,
    required this.qty,
    required this.unit,
    required this.category,
  });

  final String key;
  final String name;
  final int qty;
  final String unit;
  final String category;

  PantryItem copyWith({
    String? key,
    String? name,
    int? qty,
    String? unit,
    String? category,
  }) {
    return PantryItem(
      key: key ?? this.key,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'qty': qty,
        'unit': unit,
        'category': category,
      };

  factory PantryItem.fromJson(String rawKey, Map<String, dynamic> json) {
    final normKey = DiscreteMathEngine.normalizeKey(rawKey);
    return PantryItem(
      key: normKey,
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : DiscreteMathEngine.formatElementLabel(normKey),
      qty: (json['qty'] as num?)?.toInt() ?? 0,
      unit: (json['unit'] as String?) ?? 'buah',
      category: (json['category'] as String?) ?? IngredientCategories.minumanLainnya,
    );
  }
}

/// Kebutuhan satu bahan dalam sebuah Resep R_i.
@immutable
class RecipeIngredient {
  const RecipeIngredient({
    required this.key,
    required this.name,
    required this.qty,
    required this.unit,
  });

  final String key;
  final String name;
  final int qty;
  final String unit;

  RecipeIngredient copyWith({
    String? key,
    String? name,
    int? qty,
    String? unit,
  }) {
    return RecipeIngredient(
      key: key ?? this.key,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'qty': qty,
        'unit': unit,
      };

  factory RecipeIngredient.fromJson(String rawKey, Map<String, dynamic> json) {
    final normKey = DiscreteMathEngine.normalizeKey(rawKey);
    return RecipeIngredient(
      key: normKey,
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : DiscreteMathEngine.formatElementLabel(normKey),
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      unit: (json['unit'] as String?) ?? 'buah',
    );
  }
}

/// Model Resep Makanan/Minuman (PRD §5 Modul 2 & §7.1 JSON Schema).
@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.prepMinutes,
    required this.description,
    required this.ingredients,
  });

  final String id;
  final String name;
  final String category;
  final int prepMinutes;
  final String description;
  final Map<String, RecipeIngredient> ingredients;

  /// Representasi Multiset murni: `Map<String, int>`
  Map<String, int> get multiset => {
        for (final entry in ingredients.entries)
          if (entry.value.qty > 0) entry.key: entry.value.qty,
      };

  /// Representasi Himpunan Dasar: `Set<String>`
  Set<String> get ingredientSet => DiscreteMathEngine.supportSet(multiset);

  Recipe copyWith({
    String? id,
    String? name,
    String? category,
    int? prepMinutes,
    String? description,
    Map<String, RecipeIngredient>? ingredients,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'prepMinutes': prepMinutes,
        'description': description,
        'ingredients': {
          for (final entry in ingredients.entries) entry.key: entry.value.toJson(),
        },
      };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIng = (json['ingredients'] as Map<String, dynamic>?) ?? {};
    final parsed = <String, RecipeIngredient>{};
    for (final entry in rawIng.entries) {
      final norm = DiscreteMathEngine.normalizeKey(entry.key);
      if (norm.isNotEmpty && entry.value is Map<String, dynamic>) {
        parsed[norm] = RecipeIngredient.fromJson(
          norm,
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return Recipe(
      id: (json['id'] as String?) ?? 'rec_${DateTime.now().millisecondsSinceEpoch}',
      name: (json['name'] as String?) ?? 'Resep Tanpa Nama',
      category: (json['category'] as String?) ?? 'Menu Utama',
      prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 15,
      description: (json['description'] as String?) ?? '',
      ingredients: parsed,
    );
  }
}

/// Item Menu Kedai/Kafe untuk Generator Paket Promo berbasis Power Set P(M).
@immutable
class CafeMenuItem {
  const CafeMenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  final String id;
  final String name;
  final String category;

  /// Harga satuan normal dalam Rupiah (IDR).
  final int price;

  CafeMenuItem copyWith({
    String? id,
    String? name,
    String? category,
    int? price,
  }) {
    return CafeMenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
      };

  factory CafeMenuItem.fromJson(Map<String, dynamic> json) {
    return CafeMenuItem(
      id: (json['id'] as String?) ?? 'menu_${DateTime.now().millisecondsSinceEpoch}',
      name: (json['name'] as String?) ?? 'Menu',
      category: (json['category'] as String?) ?? 'Minuman',
      price: (json['price'] as num?)?.toInt() ?? 15000,
    );
  }
}

/// Paket Bundling hasil anggota Himpunan Kuasa P ∈ P(M) (FR-4.2 & FR-4.3).
@immutable
class BundlePackage {
  const BundlePackage({
    required this.code,
    required this.items,
    required this.normalPrice,
    required this.discountPercent,
    required this.discountAmount,
    required this.promoPrice,
  });

  final String code;
  final List<CafeMenuItem> items;
  final int normalPrice;
  final int discountPercent;
  final int discountAmount;
  final int promoPrice;

  int get cardinality => items.length;
}

/// Catatan jejak operasi matematika untuk ditampilkan secara real-time di Math Inspector.
@immutable
class MathTraceEntry {
  const MathTraceEntry({
    required this.title,
    required this.conceptTag,
    required this.formula,
    required this.detail,
    required this.timestamp,
  });

  final String title;
  final String conceptTag;
  final String formula;
  final String detail;
  final DateTime timestamp;
}
