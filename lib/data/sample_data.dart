import '../models/pantry_models.dart';

/// Dataset contoh kurasi akademik (PRD §6 "Muat Data Contoh / Load Sample Data").
/// Dirancang agar seluruh 11 konsep Himpunan & Multiset langsung terlihat nyata.
class SampleData {
  SampleData._();

  static const List<MapEntry<String, String>> commonAllergenOptions = [
    MapEntry('kacang', 'Kacang'),
    MapEntry('udang', 'Udang'),
    MapEntry('susu_cair', 'Susu Cair'),
    MapEntry('telur', 'Telur'),
    MapEntry('tepung_terigu', 'Tepung Terigu (Gluten)'),
    MapEntry('keju_cheddar', 'Keju'),
    MapEntry('ikan_tuna', 'Ikan Laut'),
  ];

  static Set<String> initialAllergens() => {'kacang', 'udang'};

  static Map<String, PantryItem> initialPantry() => {
        'telur': const PantryItem(
          key: 'telur',
          name: 'Telur',
          qty: 6,
          unit: 'butir',
          category: IngredientCategories.protein,
        ),
        'tepung_terigu': const PantryItem(
          key: 'tepung_terigu',
          name: 'Tepung Terigu',
          qty: 500,
          unit: 'gram',
          category: IngredientCategories.karbohidrat,
        ),
        'susu_cair': const PantryItem(
          key: 'susu_cair',
          name: 'Susu Cair',
          qty: 400,
          unit: 'ml',
          category: IngredientCategories.susuOlahan,
        ),
        'gula_pasir': const PantryItem(
          key: 'gula_pasir',
          name: 'Gula Pasir',
          qty: 250,
          unit: 'gram',
          category: IngredientCategories.bumbuRempah,
        ),
        'mentega': const PantryItem(
          key: 'mentega',
          name: 'Mentega',
          qty: 150,
          unit: 'gram',
          category: IngredientCategories.susuOlahan,
        ),
        'nasi_putih': const PantryItem(
          key: 'nasi_putih',
          name: 'Nasi Putih',
          qty: 2,
          unit: 'porsi',
          category: IngredientCategories.karbohidrat,
        ),
        'bawang_putih': const PantryItem(
          key: 'bawang_putih',
          name: 'Bawang Putih',
          qty: 5,
          unit: 'siung',
          category: IngredientCategories.bumbuRempah,
        ),
        'kecap_manis': const PantryItem(
          key: 'kecap_manis',
          name: 'Kecap Manis',
          qty: 100,
          unit: 'ml',
          category: IngredientCategories.bumbuRempah,
        ),
        'ayam_fillet': const PantryItem(
          key: 'ayam_fillet',
          name: 'Ayam Fillet',
          qty: 200,
          unit: 'gram',
          category: IngredientCategories.protein,
        ),
        'kopi_bubuk': const PantryItem(
          key: 'kopi_bubuk',
          name: 'Kopi Bubuk',
          qty: 100,
          unit: 'gram',
          category: IngredientCategories.minumanLainnya,
        ),
      };

  static List<Recipe> initialRecipes() => [
        // 1. SIAP MASAK (R ⊆_m S)
        const Recipe(
          id: 'rec_pancake',
          name: 'Pancake Sederhana',
          category: 'Sarapan',
          prepMinutes: 15,
          description: 'Pancake lembut klasik untuk sarapan praktis dari bahan pokok dapur.',
          ingredients: {
            'telur': RecipeIngredient(key: 'telur', name: 'Telur', qty: 2, unit: 'butir'),
            'tepung_terigu': RecipeIngredient(
                key: 'tepung_terigu', name: 'Tepung Terigu', qty: 200, unit: 'gram'),
            'susu_cair':
                RecipeIngredient(key: 'susu_cair', name: 'Susu Cair', qty: 200, unit: 'ml'),
            'gula_pasir':
                RecipeIngredient(key: 'gula_pasir', name: 'Gula Pasir', qty: 30, unit: 'gram'),
            'mentega':
                RecipeIngredient(key: 'mentega', name: 'Mentega', qty: 30, unit: 'gram'),
          },
        ),

        // 2. SIAP MASAK & HIMPUNAN SAMA (R_waffle = R_pancake secara himpunan jenis bahan!)
        const Recipe(
          id: 'rec_waffle',
          name: 'Waffle Renyah Pagi',
          category: 'Sarapan',
          prepMinutes: 20,
          description:
              'Memiliki himpunan jenis bahan identik dengan Pancake (A = B), namun takaran multiset berbeda.',
          ingredients: {
            'telur': RecipeIngredient(key: 'telur', name: 'Telur', qty: 2, unit: 'butir'),
            'tepung_terigu': RecipeIngredient(
                key: 'tepung_terigu', name: 'Tepung Terigu', qty: 250, unit: 'gram'),
            'susu_cair':
                RecipeIngredient(key: 'susu_cair', name: 'Susu Cair', qty: 180, unit: 'ml'),
            'gula_pasir':
                RecipeIngredient(key: 'gula_pasir', name: 'Gula Pasir', qty: 40, unit: 'gram'),
            'mentega':
                RecipeIngredient(key: 'mentega', name: 'Mentega', qty: 50, unit: 'gram'),
          },
        ),

        // 3. SIAP MASAK (R ⊆_m S)
        const Recipe(
          id: 'rec_nasgor',
          name: 'Nasi Goreng Ayam Spesial',
          category: 'Menu Utama',
          prepMinutes: 15,
          description: 'Nasi goreng rumahan gurih manis dengan potongan ayam fillet dan telur.',
          ingredients: {
            'nasi_putih':
                RecipeIngredient(key: 'nasi_putih', name: 'Nasi Putih', qty: 2, unit: 'porsi'),
            'telur': RecipeIngredient(key: 'telur', name: 'Telur', qty: 2, unit: 'butir'),
            'ayam_fillet':
                RecipeIngredient(key: 'ayam_fillet', name: 'Ayam Fillet', qty: 100, unit: 'gram'),
            'bawang_putih': RecipeIngredient(
                key: 'bawang_putih', name: 'Bawang Putih', qty: 3, unit: 'siung'),
            'kecap_manis':
                RecipeIngredient(key: 'kecap_manis', name: 'Kecap Manis', qty: 30, unit: 'ml'),
          },
        ),

        // 4. SIAP MASAK (|R| = 3, ekuivalen kardinalitas dengan Smoothie Mangga)
        const Recipe(
          id: 'rec_kopisusu',
          name: 'Es Kopi Susu Klasik',
          category: 'Minuman Kedai',
          prepMinutes: 5,
          description: 'Racikan kopi susu manis favorit kedai dengan 3 bahan dasar.',
          ingredients: {
            'kopi_bubuk':
                RecipeIngredient(key: 'kopi_bubuk', name: 'Kopi Bubuk', qty: 25, unit: 'gram'),
            'susu_cair':
                RecipeIngredient(key: 'susu_cair', name: 'Susu Cair', qty: 150, unit: 'ml'),
            'gula_pasir':
                RecipeIngredient(key: 'gula_pasir', name: 'Gula Pasir', qty: 20, unit: 'gram'),
          },
        ),

        // 5. KURANG SEBAGIAN — KASUS KHUSUS: R_set ⊆ S_set namun R ⊈_m S (takaran kurang!)
        const Recipe(
          id: 'rec_bolu_jumbo',
          name: 'Bolu Mentega Loyang Besar',
          category: 'Camilan',
          prepMinutes: 45,
          description:
              'Seluruh jenis bahannya ada di dapur (R ⊆ S), tetapi jumlah telur & mentega belum mencukupi (R ⊈_m S).',
          ingredients: {
            'telur': RecipeIngredient(key: 'telur', name: 'Telur', qty: 8, unit: 'butir'),
            'tepung_terigu': RecipeIngredient(
                key: 'tepung_terigu', name: 'Tepung Terigu', qty: 300, unit: 'gram'),
            'gula_pasir':
                RecipeIngredient(key: 'gula_pasir', name: 'Gula Pasir', qty: 200, unit: 'gram'),
            'mentega':
                RecipeIngredient(key: 'mentega', name: 'Mentega', qty: 200, unit: 'gram'),
          },
        ),

        // 6. KURANG SEBAGIAN (R ∩ S ≠ ∅, ada jenis bahan yang belum dimiliki)
        const Recipe(
          id: 'rec_miegoreng',
          name: 'Mie Goreng Tek-Tek',
          category: 'Menu Utama',
          prepMinutes: 20,
          description: 'Mie goreng bumbu bawang kecap; butuh tambahan mie telur dan sawi hijau.',
          ingredients: {
            'mie_telur':
                RecipeIngredient(key: 'mie_telur', name: 'Mie Telur', qty: 2, unit: 'bungkus'),
            'telur': RecipeIngredient(key: 'telur', name: 'Telur', qty: 2, unit: 'butir'),
            'ayam_fillet':
                RecipeIngredient(key: 'ayam_fillet', name: 'Ayam Fillet', qty: 100, unit: 'gram'),
            'bawang_putih': RecipeIngredient(
                key: 'bawang_putih', name: 'Bawang Putih', qty: 2, unit: 'siung'),
            'kecap_manis':
                RecipeIngredient(key: 'kecap_manis', name: 'Kecap Manis', qty: 25, unit: 'ml'),
            'sawi_hijau':
                RecipeIngredient(key: 'sawi_hijau', name: 'Sawi Hijau', qty: 100, unit: 'gram'),
          },
        ),

        // 7. KURANG SEBAGIAN
        const Recipe(
          id: 'rec_rotibakar',
          name: 'Roti Bakar Keju Susu',
          category: 'Camilan',
          prepMinutes: 10,
          description: 'Roti panggang mentega dengan taburan keju cheddar parut.',
          ingredients: {
            'roti_tawar':
                RecipeIngredient(key: 'roti_tawar', name: 'Roti Tawar', qty: 4, unit: 'lembar'),
            'mentega':
                RecipeIngredient(key: 'mentega', name: 'Mentega', qty: 30, unit: 'gram'),
            'keju_cheddar': RecipeIngredient(
                key: 'keju_cheddar', name: 'Keju Cheddar', qty: 50, unit: 'gram'),
            'susu_cair':
                RecipeIngredient(key: 'susu_cair', name: 'Susu Cair', qty: 50, unit: 'ml'),
          },
        ),

        // 8. SALING LEPAS / TIDAK TERSEDIA (R ∩ S = ∅)
        const Recipe(
          id: 'rec_salad',
          name: 'Salad Sayur Mediterania',
          category: 'Sarapan',
          prepMinutes: 10,
          description: 'Himpunan bahannya saling lepas dengan stok dapur saat ini (R ∩ S = ∅).',
          ingredients: {
            'selada_romaine': RecipeIngredient(
                key: 'selada_romaine', name: 'Selada Romaine', qty: 150, unit: 'gram'),
            'tomat_ceri':
                RecipeIngredient(key: 'tomat_ceri', name: 'Tomat Ceri', qty: 100, unit: 'gram'),
            'timun_jepang':
                RecipeIngredient(key: 'timun_jepang', name: 'Timun Jepang', qty: 1, unit: 'buah'),
            'minyak_zaitun':
                RecipeIngredient(key: 'minyak_zaitun', name: 'Minyak Zaitun', qty: 2, unit: 'sdm'),
          },
        ),

        // 9. SALING LEPAS & EKUIVALEN KARDINALITAS |R|=3 dengan Es Kopi Susu
        const Recipe(
          id: 'rec_smoothie',
          name: 'Smoothie Mangga Tropis',
          category: 'Minuman Kedai',
          prepMinutes: 5,
          description: 'Minuman segar 3 bahan (ekuivalen |R|=3 dengan Es Kopi Susu, R ∩ S = ∅).',
          ingredients: {
            'mangga_harum_manis': RecipeIngredient(
                key: 'mangga_harum_manis', name: 'Mangga Harum Manis', qty: 2, unit: 'buah'),
            'yogurt_plain':
                RecipeIngredient(key: 'yogurt_plain', name: 'Yogurt Plain', qty: 150, unit: 'ml'),
            'madu_murni':
                RecipeIngredient(key: 'madu_murni', name: 'Madu Murni', qty: 2, unit: 'sdm'),
          },
        ),

        // 10. MENGANDUNG ALERGEN (R ∩ A ≠ ∅ dengan A = {kacang, udang})
        const Recipe(
          id: 'rec_udang_kacang',
          name: 'Udang Tumis Saus Kacang',
          category: 'Menu Utama',
          prepMinutes: 20,
          description: 'Mengandung udang & kacang sehingga otomatis tersaring saat filter alergen aktif.',
          ingredients: {
            'udang': RecipeIngredient(key: 'udang', name: 'Udang', qty: 250, unit: 'gram'),
            'kacang': RecipeIngredient(key: 'kacang', name: 'Kacang', qty: 100, unit: 'gram'),
            'bawang_putih': RecipeIngredient(
                key: 'bawang_putih', name: 'Bawang Putih', qty: 3, unit: 'siung'),
            'kecap_manis':
                RecipeIngredient(key: 'kecap_manis', name: 'Kecap Manis', qty: 20, unit: 'ml'),
          },
        ),
      ];

  static Set<String> initialMealPlanSelection() => {
        'rec_pancake',
        'rec_miegoreng',
        'rec_bolu_jumbo',
      };

  static List<CafeMenuItem> initialCafeMenus() => const [
        CafeMenuItem(
          id: 'menu_kopi',
          name: 'Kopi Susu Aren',
          category: 'Minuman',
          price: 18000,
        ),
        CafeMenuItem(
          id: 'menu_roti',
          name: 'Roti Bakar Cokelat',
          category: 'Camilan',
          price: 15000,
        ),
        CafeMenuItem(
          id: 'menu_kentang',
          name: 'Kentang Goreng Crispy',
          category: 'Camilan',
          price: 16000,
        ),
        CafeMenuItem(
          id: 'menu_esteh',
          name: 'Es Teh Lemon',
          category: 'Minuman',
          price: 10000,
        ),
        CafeMenuItem(
          id: 'menu_croissant',
          name: 'Croissant Butter',
          category: 'Pastry',
          price: 22000,
        ),
        CafeMenuItem(
          id: 'menu_ricebowl',
          name: 'Rice Bowl Ayam Teriyaki',
          category: 'Menu Utama',
          price: 28000,
        ),
        CafeMenuItem(
          id: 'menu_matcha',
          name: 'Matcha Cream Latte',
          category: 'Minuman',
          price: 24000,
        ),
        CafeMenuItem(
          id: 'menu_pisang',
          name: 'Pisang Goreng Keju',
          category: 'Camilan',
          price: 14000,
        ),
      ];

  static Set<String> initialSelectedMenuIds() => {
        'menu_kopi',
        'menu_roti',
        'menu_kentang',
        'menu_esteh',
      };
}
