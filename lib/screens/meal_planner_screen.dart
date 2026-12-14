import 'package:flutter/material.dart';

import '../core/math_engine.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/academic_mode_scope.dart';
import '../widgets/common_widgets.dart';
import '../widgets/math_inspector_panel.dart';

/// Layar Modul 3: Rencana Makan & Daftar Belanja Otomatis
/// (Di balik layar: Perampatan ⋂ Rᵢ & ⋃ Rᵢ, Penjumlahan Multiset ∑ Rᵢ, dan Selisih T \_m S).
class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  void _completeShopping(BuildContext context, {required bool onlyChecked}) {
    final snapshot = controller.completeShopping(onlyChecked: onlyChecked);
    if (snapshot == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false,
        content: const Text(
          'Daftar belanja sudah ditambahkan ke Stok Dapur.',
        ),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () => controller.restorePantrySnapshot(
            snapshot,
            reason: 'Undo Belanja Meal Plan',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final labels = controller.elementLabels;
    final units = controller.elementUnits;
    final academic = context.isAcademicMode;

    final selectedRecipes = controller.selectedMealPlanRecipes;
    final coreIntersection = controller.mealPlanCoreIntersection;
    final totalUnion = controller.mealPlanTotalUnion;
    final demandMultiset = controller.mealPlanDemandMultiset;
    final shoppingMultiset = controller.mealPlanShoppingMultiset;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        // Header
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rencana Makan & Daftar Belanja',
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih beberapa resep untuk jadwal makanmu. Daftar belanja otomatis menyesuaikan sisa stok di dapur.',
                  style: context.textTheme.bodyMedium?.copyWith(color: sp.mutedText),
                ),
              ],
            ),
            if (selectedRecipes.isNotEmpty)
              OutlinedButton.icon(
                onPressed: controller.clearMealPlanSelection,
                icon: const Icon(Icons.playlist_remove_rounded, size: 18),
                label: const Text('Reset Pilihan'),
              ),
          ],
        ),

        const SizedBox(height: 16),

        // Ringkasan Metrik
        OperationalStatStrip(
          items: [
            OperationalStatItem(
              label: 'Menu Dipilih',
              value: '${selectedRecipes.length}',
              mathSymbol: 'n resep',
              icon: Icons.event_note_rounded,
              accentColor: scheme.primary,
            ),
            OperationalStatItem(
              label: 'Bahan Wajib Ada',
              value: '${coreIntersection.length}',
              mathSymbol: '|⋂ Rᵢ|',
              icon: Icons.center_focus_strong_rounded,
              accentColor: sp.mathFg,
            ),
            OperationalStatItem(
              label: 'Total Jenis Bahan',
              value: '${totalUnion.length}',
              mathSymbol: '|⋃ Rᵢ|',
              icon: Icons.hub_rounded,
              accentColor: sp.culinaryAccent,
            ),
            OperationalStatItem(
              label: 'Item Perlu Dibeli',
              value: '${shoppingMultiset.length}',
              mathSymbol: '|T \\_m S|',
              icon: Icons.shopping_cart_checkout_rounded,
              accentColor: shoppingMultiset.isEmpty ? sp.readyFg : sp.partialFg,
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Panel Lipat "Lihat Logika Matematika" — hanya muncul saat Mode Akademik aktif
        if (academic) ...[
        CollapsibleMathPanel(
          moduleTitle: 'Perampatan Operasi & Selisih Multiset',
          conceptBadges: const [
            'Perampatan Irisan ⋂ Rᵢ',
            'Perampatan Gabungan ⋃ Rᵢ',
            'Penjumlahan Multiset ∑ Rᵢ',
            'Selisih Multiset T \\_m S',
            'S +_m Belanja',
          ],
          equations: [
            MathEquationRowData(
              label: 'Perampatan Irisan — Bahan Pokok Wajib (FR-3.2)',
              expression:
                  '⋂_{i=1}^${selectedRecipes.length} R_i = ${DiscreteMathEngine.formatSetNotation(coreIntersection, labels: labels)}',
              explanation:
                  'Bahan yang selalu muncul di seluruh resep terpilih.',
            ),
            MathEquationRowData(
              label: 'Perampatan Gabungan — Total Variasi Bahan (FR-3.2)',
              expression:
                  '⋃_{i=1}^${selectedRecipes.length} R_i = ${DiscreteMathEngine.formatSetNotation(totalUnion, labels: labels)}',
            ),
            MathEquationRowData(
              label: 'Total Kebutuhan Multiset (T = R₁ +_m R₂ +_m ... +_m Rₙ)',
              expression:
                  'T = ${DiscreteMathEngine.formatMultisetNotation(demandMultiset, labels: labels)}',
            ),
            MathEquationRowData(
              label: 'Daftar Belanja Eksak (Belanja = T \\_m S)',
              expression:
                  'Belanja = ${DiscreteMathEngine.formatMultisetNotation(shoppingMultiset, labels: labels)}',
              explanation:
                  'm_{T \\ S}(x) = max(0, m_T(x) - m_S(x)). Menekan Selesai Belanja mengeksekusi S_baru = S +_m Belanja.',
            ),
          ],
          dartSnippet: '''
// Perampatan Irisan & Gabungan n Resep (FR-3.2):
final Set<String> coreStaples = DiscreteMathEngine.generalizedIntersection(recipeSets);
final Set<String> allVarieties = DiscreteMathEngine.generalizedUnion(recipeSets);

// Total kebutuhan & Kekurangan Belanja Multiset (Alur 2):
final Map<String, int> totalDemand = DiscreteMathEngine.generalizedMultisetSum(recipeMultisets);
final Map<String, int> shoppingList = DiscreteMathEngine.multisetDifference(totalDemand, pantryMultiset);
final Map<String, int> restockedPantry = DiscreteMathEngine.multisetSum(pantryMultiset, shoppingList);''',
        ),
        const SizedBox(height: 16),
        ],

        // Tata Letak Responsif 2 Kolom (Desktop) atau Bertumpuk (Mobile)
        LayoutBuilder(
          builder: (context, constraints) {
            final isTwoCol = constraints.maxWidth >= 880;
            final recipePickerCard = _buildRecipeSelectorCard(context);
            final analysisAndShoppingCol = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGeneralizedSetCard(
                  context,
                  selectedCount: selectedRecipes.length,
                  coreIntersection: coreIntersection,
                  totalUnion: totalUnion,
                  labels: labels,
                ),
                const SizedBox(height: 14),
                _buildShoppingListCard(
                  context,
                  selectedCount: selectedRecipes.length,
                  demandMultiset: demandMultiset,
                  shoppingMultiset: shoppingMultiset,
                  labels: labels,
                  units: units,
                ),
              ],
            );

            if (isTwoCol) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: recipePickerCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 6, child: analysisAndShoppingCol),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                recipePickerCard,
                const SizedBox(height: 14),
                analysisAndShoppingCol,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecipeSelectorCard(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final academic = context.isAcademicMode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.checklist_rtl_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    academic
                        ? '1. Pilih Resep Rencana Makan (R₁, …, Rₙ)'
                        : '1. Pilih Menu Rencana Makan',
                    style: context.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Centang beberapa resep untuk menggabungkan kebutuhan bahan beberapa hari ke depan.',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (final recipe in controller.recipes) ...[
              Builder(
                builder: (context) {
                  final selected = controller.mealPlanRecipeIds.contains(recipe.id);
                  final eval = controller.evaluateRecipe(recipe);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: selected
                          ? scheme.primaryContainer.withValues(alpha: 0.32)
                          : sp.subtleSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                        side: BorderSide(
                          color: selected ? scheme.primary : sp.cardBorder,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CheckboxListTile(
                        value: selected,
                        onChanged: (_) => controller.toggleMealPlanRecipe(recipe.id),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        title: Text(
                          recipe.name,
                          style: context.textTheme.titleSmall,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                academic
                                    ? '|R| = ${recipe.ingredientSet.length} bahan'
                                    : '${recipe.ingredientSet.length} bahan',
                                style: context.textTheme.bodySmall,
                              ),
                              RecipeStatusBadge(
                                status: eval.status,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralizedSetCard(
    BuildContext context, {
    required int selectedCount,
    required Set<String> coreIntersection,
    required Set<String> totalUnion,
    required Map<String, String> labels,
  }) {
    final sp = context.spColors;
    final academic = context.isAcademicMode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.kitchen_rounded, color: sp.mathFg),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    academic
                        ? '2. Ringkasan Bahan (Perampatan ⋂ Rᵢ & ⋃ Rᵢ)'
                        : '2. Ringkasan Kebutuhan Bahan',
                    style: context.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Bahan Wajib Ada (Perampatan Irisan)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: academic ? sp.mathBg : sp.subtleSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: academic ? sp.mathBorder : sp.cardBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          academic
                              ? 'Bahan Wajib Ada — Perampatan Irisan (⋂ Rᵢ)'
                              : 'Bahan Wajib Ada',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: academic
                                ? sp.mathFg
                                : context.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      SoftTag(
                        label: '${coreIntersection.length} bahan',
                        academicFormula: '|⋂ Rᵢ| = ${coreIntersection.length}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bahan yang dipakai di semua resep yang kamu pilih.',
                    style: context.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  if (selectedCount == 0)
                    Text(
                      'Pilih minimal 1 resep untuk melihat bahan pokok utamanya.',
                      style: context.textTheme.bodySmall,
                    )
                  else if (coreIntersection.isEmpty)
                    Text(
                      academic
                          ? '⋂ Rᵢ = ∅ (Tidak ada bahan yang dipakai bersama oleh seluruh $selectedCount resep terpilih).'
                          : 'Belum ada bahan yang dipakai di semua $selectedCount resep terpilih.',
                      style: context.textTheme.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final k in (coreIntersection.toList()..sort()))
                          Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: Icon(Icons.star_rounded,
                                size: 15, color: sp.mathFg),
                            label: Text(
                              DiscreteMathEngine.formatElementLabel(k, labels),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Perampatan Gabungan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: sp.subtleSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sp.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          academic
                              ? 'Semua Bahan yang Dibutuhkan — Perampatan Gabungan (⋃ Rᵢ)'
                              : 'Semua Bahan yang Dibutuhkan',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                      SoftTag(
                        label: '${totalUnion.length} bahan',
                        academicFormula: '|⋃ Rᵢ| = ${totalUnion.length}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (totalUnion.isEmpty)
                    Text(
                      academic ? '⋃ Rᵢ = ∅' : 'Belum ada resep yang dipilih.',
                      style: context.textTheme.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final k in (totalUnion.toList()..sort()))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.colorScheme.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: sp.cardBorder),
                            ),
                            child: Text(
                              DiscreteMathEngine.formatElementLabel(k, labels),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShoppingListCard(
    BuildContext context, {
    required int selectedCount,
    required Map<String, int> demandMultiset,
    required Map<String, int> shoppingMultiset,
    required Map<String, String> labels,
    required Map<String, String> units,
  }) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final academic = context.isAcademicMode;
    final checkedCount = controller.checkedShoppingKeys
        .where(shoppingMultiset.containsKey)
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_bag_rounded, color: sp.culinaryAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    academic
                        ? '3. Daftar Belanja (Belanja = T \\_m S)'
                        : '3. Daftar Belanja',
                    style: context.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Hanya menampilkan bahan yang stoknya kurang beserta jumlah kekurangannya.',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),

            if (selectedCount == 0)
              const GuidedEmptyState(
                icon: Icons.playlist_add_check_rounded,
                mathBadge: 'T = ∅',
                title: 'Belum ada menu dipilih',
                description:
                    'Centang minimal satu resep untuk melihat bahan apa saja yang perlu dibeli.',
              )
            else if (shoppingMultiset.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: sp.readyBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: sp.readyBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded, color: sp.readyFg, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            academic
                                ? 'Semua Stok Cukup! (T \\_m S = ∅)'
                                : 'Semua stok sudah cukup!',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: sp.readyFg,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            academic
                                ? 'Seluruh kebutuhan multiset T merupakan himpunan bagian dari stok Pantry saat ini (T ⊆ₘ S).'
                                : 'Semua bahan untuk rencana makan ini sudah tersedia di stok dapurmu.',
                            style: TextStyle(fontSize: 12.5, color: sp.readyFg),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              for (final entry in (shoppingMultiset.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key))))
                Builder(
                  builder: (context) {
                    final key = entry.key;
                    final missingQty = entry.value;
                    final totalNeed = demandMultiset[key] ?? missingQty;
                    final ownedQty = controller.pantryMultiset[key] ?? 0;
                    final unit = units[key] ?? 'buah';
                    final isChecked = controller.checkedShoppingKeys.contains(key);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: isChecked
                            ? sp.readyBg.withValues(alpha: 0.6)
                            : sp.subtleSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isChecked ? sp.readyBorder : sp.cardBorder,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: isChecked,
                          onChanged: (_) => controller.toggleShoppingItemChecked(key),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          title: Text(
                            DiscreteMathEngine.formatElementLabel(key, labels),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration:
                                  isChecked ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text(
                            'Butuh total $totalNeed $unit · Stok dapur $ownedQty $unit',
                            style: AppTheme.tabularStyle(context.textTheme.bodySmall),
                          ),
                          secondary: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: sp.partialBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: sp.partialBorder),
                            ),
                            child: Text(
                              '+$missingQty $unit',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: sp.partialFg,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () =>
                        _completeShopping(context, onlyChecked: false),
                    icon: const Icon(Icons.add_task_rounded, size: 19),
                    label: Text(
                      'Sudah Dibeli (+${shoppingMultiset.length} Bahan)',
                    ),
                  ),
                  if (checkedCount > 0 && checkedCount < shoppingMultiset.length)
                    OutlinedButton.icon(
                      onPressed: () =>
                          _completeShopping(context, onlyChecked: true),
                      icon: Icon(Icons.check_box_rounded,
                          size: 18, color: scheme.primary),
                      label: Text('Simpan $checkedCount Item Tercentang'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
