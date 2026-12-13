import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/formatters.dart';
import '../core/math_engine.dart';
import '../data/sample_data.dart';
import '../models/pantry_models.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/math_inspector_panel.dart';
import '../widgets/venn_comparator_card.dart';

enum RecipeSubView {
  matcher,
  comparator,
  equivalence,
}

enum RecipeStatusFilter {
  all,
  ready,
  partial,
  disjoint,
}

/// Layar Modul 2: Manajemen Resep, Filter Alergen, Pencocokan Cerdas,
/// Komparator Beda Setangkup (R₁ ⊕ R₂), serta Himpunan Sama & Ekuivalen.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  RecipeSubView _subView = RecipeSubView.matcher;
  RecipeStatusFilter _statusFilter = RecipeStatusFilter.all;

  void _openRecipeEditor(BuildContext context, {Recipe? existing}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _RecipeEditorDialog(
        controller: widget.controller,
        existingRecipe: existing,
      ),
    );
  }

  void _openCustomAllergenDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Alergen / Pantangan (Himpunan A)'),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama bahan pantangan',
            hintText: 'Misal: Mie Telur, Kopi Bubuk, Santan',
          ),
          onSubmitted: (val) {
            if (val.trim().isNotEmpty) {
              widget.controller.toggleAllergen(val);
              Navigator.of(ctx).pop();
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (textCtrl.text.trim().isNotEmpty) {
                widget.controller.toggleAllergen(textCtrl.text);
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Tambahkan ke A'),
          ),
        ],
      ),
    ).whenComplete(textCtrl.dispose);
  }

  void _cookNow(BuildContext context, Recipe recipe) {
    final snapshot = widget.controller.cookRecipeNow(recipe);
    if (snapshot == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Memasak "${recipe.name}" — stok dikurangi otomatis (S_baru = S \\_m R).',
        ),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () => widget.controller.restorePantrySnapshot(
            snapshot,
            reason: 'Undo Masak ${recipe.name}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final labels = ctrl.elementLabels;

    final allEvaluated = ctrl.evaluatedRecipes;
    final readyCount = allEvaluated
        .where((e) => e.$2.status == RecipeMatchStatus.ready && e.$2.isAllergenSafe)
        .length;
    final partialCount = allEvaluated
        .where((e) => e.$2.status == RecipeMatchStatus.partial && e.$2.isAllergenSafe)
        .length;
    final disjointCount = allEvaluated
        .where((e) => e.$2.status == RecipeMatchStatus.disjoint && e.$2.isAllergenSafe)
        .length;

    final filteredRecipes = allEvaluated.where((pair) {
      return switch (_statusFilter) {
        RecipeStatusFilter.all => true,
        RecipeStatusFilter.ready => pair.$2.status == RecipeMatchStatus.ready,
        RecipeStatusFilter.partial => pair.$2.status == RecipeMatchStatus.partial,
        RecipeStatusFilter.disjoint => pair.$2.status == RecipeMatchStatus.disjoint,
      };
    }).toList();

    // Resep yang sedang diinspeksi untuk panel matematika
    final sampleRec = ctrl.recipes.isNotEmpty
        ? ctrl.recipes.firstWhere(
            (r) => r.id == ctrl.inspectedRecipeId,
            orElse: () => ctrl.recipes.first,
          )
        : null;
    final sampleEval = sampleRec != null ? ctrl.evaluateRecipe(sampleRec) : null;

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
                  'Pencocokan Resep & Analisis Himpunan',
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Klasifikasi otomatis berbasis Himpunan Bagian (R ⊆ₘ S), Filter Alergen (R ∩ A = ∅), dan Beda Setangkup.',
                  style: context.textTheme.bodyMedium?.copyWith(color: sp.mutedText),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => _openRecipeEditor(context),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Buat Resep Baru'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Sub-view Switcher
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<RecipeSubView>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: RecipeSubView.matcher,
                icon: Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text('Pencocokan Resep'),
              ),
              ButtonSegment(
                value: RecipeSubView.comparator,
                icon: Icon(Icons.compare_arrows_rounded, size: 18),
                label: Text('Bandingkan 2 Resep (R₁ ⊕ R₂)'),
              ),
              ButtonSegment(
                value: RecipeSubView.equivalence,
                icon: Icon(Icons.balance_rounded, size: 18),
                label: Text('Sama & Ekuivalen (A=B, |A|=|B|)'),
              ),
            ],
            selected: {_subView},
            onSelectionChanged: (s) => setState(() => _subView = s.first),
          ),
        ),

        const SizedBox(height: 14),

        // Panel Lipat "Lihat Logika Matematika" (FR-5.1 & FR-5.2)
        CollapsibleMathPanel(
          moduleTitle: 'Smart Recipe Matcher & Alergen',
          conceptBadges: const [
            'Himpunan Bagian R ⊆ₘ S',
            'Saling Lepas R ∩ A = ∅',
            'Kecocokan |S ∩ R|/|R|',
            'Beda Setangkup R₁ ⊕ R₂',
            'Himpunan Sama & Ekuivalen',
          ],
          equations: [
            MathEquationRowData(
              label: 'Filter Alergen / Pantangan (Saling Lepas)',
              expression:
                  'A = ${DiscreteMathEngine.formatSetNotation(ctrl.allergens, labels: labels)}  ⇒  Syarat tampil: R_i ∩ A = ∅',
              explanation:
                  'Saat ini ${ctrl.allergenBlockedCount} resep beririsan dengan A (R_i ∩ A ≠ ∅).',
            ),
            if (sampleRec != null && sampleEval != null) ...[
              MathEquationRowData(
                label: 'Inspeksi Resep Aktif: ${sampleRec.name}',
                expression:
                    'R = ${DiscreteMathEngine.formatMultisetNotation(sampleRec.multiset, labels: labels)}',
              ),
              MathEquationRowData(
                label: 'Irisan & Kekurangan terhadap Pantry S',
                expression:
                    'S ∩ R = ${DiscreteMathEngine.formatSetNotation(sampleEval.ownedSet, labels: labels)}  |  '
                    'R \\_m S = ${DiscreteMathEngine.formatMultisetNotation(sampleEval.shortageMultiset, labels: labels)}',
                explanation:
                    'Kecocokan = (${sampleEval.ownedSet.length} / ${sampleEval.recipeSet.length}) × 100% = ${AppFormatters.percentage(sampleEval.setMatchPercentage)}.',
              ),
            ],
          ],
          dartSnippet: '''
// 1. Cek Saling Lepas dengan Alergen (O(1) lookup per elemen):
final bool isAllergenSafe = recipeSet.intersection(allergenSet).isEmpty;

// 2. Persentase Kecocokan Himpunan (FR-2.3):
final double matchPct = (pantrySet.intersection(recipeSet).length / recipeSet.length) * 100;

// 3. Masak Sekarang -> Selisih Multiset S_baru = S \\_m R:
// m_{S \\ R}(x) = max(0, m_S(x) - m_R(x))
final Map<String, int> nextPantry = DiscreteMathEngine.multisetDifference(S, R);''',
        ),

        const SizedBox(height: 16),

        if (_subView == RecipeSubView.comparator)
          VennComparatorCard(controller: ctrl)
        else if (_subView == RecipeSubView.equivalence)
          _EquivalenceAndDuplicateSection(controller: ctrl)
        else ...[
          // Panel Filter Alergen A (FR-2.2)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Himpunan Alergen / Pantangan A (Menyaring R ∩ A = ∅)',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _openCustomAllergenDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Alergen Lain'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opt in _buildAllergenDisplayList(ctrl))
                        FilterChip(
                          selected: ctrl.allergens.contains(opt.key),
                          label: Text(opt.value),
                          selectedColor: sp.disjointBg,
                          checkmarkColor: sp.disjointFg,
                          side: BorderSide(
                            color: ctrl.allergens.contains(opt.key)
                                ? sp.disjointBorder
                                : sp.cardBorder,
                          ),
                          onSelected: (_) => ctrl.toggleAllergen(opt.key),
                        ),
                    ],
                  ),
                  if (ctrl.allergenBlockedCount > 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.filter_alt_outlined,
                          size: 16,
                          color: sp.disjointFg,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${ctrl.allergenBlockedCount} resep disembunyikan karena mengandung alergen (R ∩ A ≠ ∅).',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: sp.disjointFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Switch(
                          value: ctrl.showAllergenBlockedRecipes,
                          onChanged: ctrl.setShowAllergenBlockedRecipes,
                        ),
                        Text(
                          'Inspeksi',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Filter 3 Kategori Status Kecocokan (Alur 1.3)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusFilterPill(
                  label: 'Semua (${allEvaluated.length})',
                  selected: _statusFilter == RecipeStatusFilter.all,
                  color: scheme.primary,
                  onTap: () =>
                      setState(() => _statusFilter = RecipeStatusFilter.all),
                ),
                const SizedBox(width: 8),
                _StatusFilterPill(
                  label: 'Siap Masak ($readyCount)',
                  selected: _statusFilter == RecipeStatusFilter.ready,
                  color: sp.readyFg,
                  icon: Icons.check_circle_rounded,
                  onTap: () =>
                      setState(() => _statusFilter = RecipeStatusFilter.ready),
                ),
                const SizedBox(width: 8),
                _StatusFilterPill(
                  label: 'Kurang Sebagian ($partialCount)',
                  selected: _statusFilter == RecipeStatusFilter.partial,
                  color: sp.partialFg,
                  icon: Icons.timelapse_rounded,
                  onTap: () =>
                      setState(() => _statusFilter = RecipeStatusFilter.partial),
                ),
                const SizedBox(width: 8),
                _StatusFilterPill(
                  label: 'Saling Lepas ($disjointCount)',
                  selected: _statusFilter == RecipeStatusFilter.disjoint,
                  color: sp.disjointFg,
                  icon: Icons.do_not_disturb_on_rounded,
                  onTap: () =>
                      setState(() => _statusFilter = RecipeStatusFilter.disjoint),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (filteredRecipes.isEmpty)
            GuidedEmptyState(
              icon: Icons.menu_book_rounded,
              mathBadge: 'Koleksi Terfilter = ∅',
              title: 'Tidak Ada Resep pada Kategori Ini',
              description:
                  'Ubah filter status kecocokan, tambahkan stok ke Pantry, atau buat resep baru.',
              primaryActionLabel: 'Tampilkan Semua Resep',
              onPrimaryAction: () =>
                  setState(() => _statusFilter = RecipeStatusFilter.all),
            )
          else
            for (final (recipe, eval) in filteredRecipes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RecipeMatchCard(
                  recipe: recipe,
                  evaluation: eval,
                  controller: ctrl,
                  isInspected: ctrl.inspectedRecipeId == recipe.id,
                  onInspect: () => ctrl.setInspectedRecipe(recipe.id),
                  onCookNow: () => _cookNow(context, recipe),
                  onEdit: () => _openRecipeEditor(context, existing: recipe),
                  onDelete: () => ctrl.deleteRecipe(recipe.id),
                ),
              ),
        ],
      ],
    );
  }

  List<MapEntry<String, String>> _buildAllergenDisplayList(PantryController ctrl) {
    final labels = ctrl.elementLabels;
    final map = <String, String>{
      for (final item in SampleData.commonAllergenOptions) item.key: item.value,
    };
    for (final custom in ctrl.allergens) {
      map.putIfAbsent(
        custom,
        () => DiscreteMathEngine.formatElementLabel(custom, labels),
      );
    }
    return map.entries.toList();
  }
}

class _StatusFilterPill extends StatelessWidget {
  const _StatusFilterPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      avatar: icon != null ? Icon(icon, size: 16, color: color) : null,
      label: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _RecipeMatchCard extends StatelessWidget {
  const _RecipeMatchCard({
    required this.recipe,
    required this.evaluation,
    required this.controller,
    required this.isInspected,
    required this.onInspect,
    required this.onCookNow,
    required this.onEdit,
    required this.onDelete,
  });

  final Recipe recipe;
  final RecipeEvaluation evaluation;
  final PantryController controller;
  final bool isInspected;
  final VoidCallback onInspect;
  final VoidCallback onCookNow;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final labels = controller.elementLabels;
    final inMealPlan = controller.mealPlanRecipeIds.contains(recipe.id);
    final canCook = evaluation.isMultisetSubset && evaluation.isAllergenSafe;

    return Card(
      key: ValueKey('recipe-${recipe.id}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isInspected ? scheme.primary : sp.cardBorder,
          width: isInspected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onInspect,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris Judul & Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              recipe.name,
                              style: context.textTheme.titleMedium?.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            RecipeStatusBadge(
                              status: evaluation.status,
                              isTypeSubsetOnly:
                                  evaluation.hasTypesButInsufficientQty,
                            ),
                            if (!evaluation.isAllergenSafe)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: sp.disjointBg,
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(color: sp.disjointBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      size: 14,
                                      color: sp.disjointFg,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Alergen: R ∩ A = ${DiscreteMathEngine.formatSetNotation(evaluation.matchedAllergens, labels: labels)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: sp.disjointFg,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${recipe.category} · ${recipe.prepMinutes} menit · Kardinalitas |R| = ${recipe.ingredientSet.length} jenis bahan',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Opsi resep ${recipe.name}',
                    onSelected: (v) {
                      if (v == 'edit') onEdit();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit Resep'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Hapus Resep'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              if (recipe.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  recipe.description,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: sp.mutedText,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Progress Kecocokan Himpunan (FR-2.3)
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: (evaluation.setMatchPercentage / 100.0).clamp(0.0, 1.0),
                        backgroundColor: sp.subtleSurface,
                        color: switch (evaluation.status) {
                          RecipeMatchStatus.ready => sp.readyFg,
                          RecipeMatchStatus.partial => sp.partialFg,
                          RecipeMatchStatus.disjoint => sp.disjointFg,
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '|S ∩ R|/|R| = ${evaluation.ownedSet.length}/${evaluation.recipeSet.length} (${AppFormatters.percentage(evaluation.setMatchPercentage)})',
                    style: AppTheme.mathStyle(
                      context,
                      fontSize: 12,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),

              if (evaluation.hasTypesButInsufficientQty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: sp.partialBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sp.partialBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded,
                          size: 16, color: sp.partialFg),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Catatan Multiset: Semua jenis bahan tersedia (R ⊆ S = 100%), '
                          'tetapi kuantitas stok belum mencukupi takaran resep (R ⊈ₘ S).',
                          style: TextStyle(fontSize: 12, color: sp.partialFg),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Rincian Komposisi Bahan
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final ing in recipe.ingredients.values)
                    _IngredientAvailabilityChip(
                      ingredient: ing,
                      ownedQty: controller.pantryMultiset[ing.key] ?? 0,
                      isAllergen: controller.allergens.contains(ing.key),
                    ),
                ],
              ),

              const SizedBox(height: 14),

              // Tombol Aksi
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: canCook ? onCookNow : null,
                    icon: const Icon(Icons.outdoor_grill_rounded, size: 18),
                    label: Text(
                      canCook
                          ? 'Masak Sekarang (S \\_m R)'
                          : (!evaluation.isAllergenSafe
                              ? 'Diblokir Alergen'
                              : 'Stok Belum Cukup'),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.toggleMealPlanRecipe(recipe.id),
                    icon: Icon(
                      inMealPlan
                          ? Icons.event_available_rounded
                          : Icons.calendar_today_rounded,
                      size: 17,
                      color: inMealPlan ? scheme.primary : null,
                    ),
                    label: Text(
                      inMealPlan ? 'Terjadwal di Meal Plan' : 'Masuk Meal Plan',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IngredientAvailabilityChip extends StatelessWidget {
  const _IngredientAvailabilityChip({
    required this.ingredient,
    required this.ownedQty,
    required this.isAllergen,
  });

  final RecipeIngredient ingredient;
  final int ownedQty;
  final bool isAllergen;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final enough = ownedQty >= ingredient.qty;
    final hasSome = ownedQty > 0 && !enough;

    final (Color bg, Color border, Color fg, IconData icon, String note) =
        isAllergen
            ? (
                sp.disjointBg,
                sp.disjointBorder,
                sp.disjointFg,
                Icons.warning_amber_rounded,
                '${ingredient.name}: ${ingredient.qty} ${ingredient.unit} (Alergen)',
              )
            : enough
                ? (
                    sp.readyBg,
                    sp.readyBorder,
                    sp.readyFg,
                    Icons.check_rounded,
                    '${ingredient.name}: ${ingredient.qty} ${ingredient.unit} (stok $ownedQty)',
                  )
                : hasSome
                    ? (
                        sp.partialBg,
                        sp.partialBorder,
                        sp.partialFg,
                        Icons.timelapse_rounded,
                        '${ingredient.name}: ada $ownedQty / butuh ${ingredient.qty} ${ingredient.unit}',
                      )
                    : (
                        sp.subtleSurface,
                        sp.cardBorder,
                        sp.mutedText,
                        Icons.shopping_bag_outlined,
                        '${ingredient.name}: kurang ${ingredient.qty} ${ingredient.unit}',
                      );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 14, color: fg)),
          const SizedBox(width: 5),
          Text(
            note,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seksi Akademik: Deteksi Himpunan Sama (A = B) & Pengelompokan Himpunan Ekuivalen (|A| = |B|).
class _EquivalenceAndDuplicateSection extends StatelessWidget {
  const _EquivalenceAndDuplicateSection({required this.controller});

  final PantryController controller;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final labels = controller.elementLabels;
    final duplicates = controller.duplicateRecipeSetPairs;
    final eqClasses = controller.recipeEquivalenceClasses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Deteksi Himpunan Sama (A = B)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.copy_all_rounded, color: sp.readyFg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Deteksi Himpunan Sama (A = B — Komposisi Bahan Identik)',
                        style: context.textTheme.titleMedium,
                      ),
                    ),
                    const MathFormulaChip(formula: 'A ⊆ B ∧ B ⊆ A'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Dua resep dinyatakan Himpunan Sama jika memakai jenis bahan yang persis sama, '
                  'meskipun takaran multiset-nya berbeda.',
                  style: context.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (duplicates.isEmpty)
                  Text(
                    'Tidak ditemukan pasangan resep dengan himpunan bahan yang identik saat ini.',
                    style: context.textTheme.bodyMedium,
                  )
                else
                  for (final (r1, r2) in duplicates)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: sp.readyBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: sp.readyBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r1.name}  =  ${r2.name}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: sp.readyFg,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Himpunan bahan: ${DiscreteMathEngine.formatSetNotation(r1.ingredientSet, labels: labels)}',
                            style: AppTheme.mathStyle(
                              context,
                              fontSize: 12,
                              color: sp.readyFg,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            DiscreteMathEngine.areEqualMultisets(
                                    r1.multiset, r2.multiset)
                                ? 'Kesamaan Multiset: R₁ =ₘ R₂ (takaran juga sama persis).'
                                : 'Kesamaan Multiset: R₁ ≠ₘ R₂ (jenis bahan sama, takaran berbeda).',
                            style: TextStyle(fontSize: 12, color: sp.readyFg),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // 2. Pengelompokan Himpunan Ekuivalen (|A| = |B|)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspaces_rounded, color: sp.mathFg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kelas Ekuivalensi Kompleksitas Resep (|A| = |B|)',
                        style: context.textTheme.titleMedium,
                      ),
                    ),
                    const MathFormulaChip(formula: '|R_i| = k'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Mengelompokkan resep dengan tingkat kompleksitas jumlah variasi bahan yang sama (ekuivalen kardinalitas).',
                  style: context.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final entry in eqClasses.entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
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
                            MathFormulaChip(formula: '|R| = ${entry.key} bahan'),
                            const SizedBox(width: 8),
                            Text(
                              '${entry.value.length} resep ekuivalen',
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final rec in entry.value)
                              Chip(
                                avatar: const Icon(Icons.restaurant_menu_rounded,
                                    size: 16),
                                label: Text(rec.name),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Dialog CRUD Pembuatan & Pengeditan Resep (FR-2.1).
class _RecipeEditorDialog extends StatefulWidget {
  const _RecipeEditorDialog({
    required this.controller,
    this.existingRecipe,
  });

  final PantryController controller;
  final Recipe? existingRecipe;

  @override
  State<_RecipeEditorDialog> createState() => _RecipeEditorDialogState();
}

class _MutableIngredientRow {
  _MutableIngredientRow({
    required String name,
    required int qty,
    required this.unit,
  })  : nameCtrl = TextEditingController(text: name),
        qtyCtrl = TextEditingController(text: '$qty');

  final TextEditingController nameCtrl;
  final TextEditingController qtyCtrl;
  String unit;

  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
  }
}

class _RecipeEditorDialogState extends State<_RecipeEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _prepCtrl;
  late String _category;
  final List<_MutableIngredientRow> _rows = [];

  static const List<String> _recipeCategories = [
    'Sarapan',
    'Menu Utama',
    'Camilan',
    'Minuman Kedai',
  ];

  @override
  void initState() {
    super.initState();
    final rec = widget.existingRecipe;
    _titleCtrl = TextEditingController(text: rec?.name ?? '');
    _descCtrl = TextEditingController(text: rec?.description ?? '');
    _prepCtrl = TextEditingController(text: '${rec?.prepMinutes ?? 15}');
    _category = (rec != null && _recipeCategories.contains(rec.category))
        ? rec.category
        : _recipeCategories[1];

    if (rec != null && rec.ingredients.isNotEmpty) {
      for (final ing in rec.ingredients.values) {
        _rows.add(_MutableIngredientRow(
          name: ing.name,
          qty: ing.qty,
          unit: CommonUnits.all.contains(ing.unit)
              ? ing.unit
              : CommonUnits.all.first,
        ));
      }
    } else {
      _rows.add(_MutableIngredientRow(name: 'Telur', qty: 2, unit: 'butir'));
      _rows.add(
          _MutableIngredientRow(name: 'Bawang Putih', qty: 2, unit: 'siung'));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _prepCtrl.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addIngredientRow([PantryItem? fromPantry]) {
    setState(() {
      _rows.add(
        _MutableIngredientRow(
          name: fromPantry?.name ?? '',
          qty: 1,
          unit: fromPantry != null && CommonUnits.all.contains(fromPantry.unit)
              ? fromPantry.unit
              : CommonUnits.all.first,
        ),
      );
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final map = <String, RecipeIngredient>{};
    for (final row in _rows) {
      final key = DiscreteMathEngine.normalizeKey(row.nameCtrl.text);
      final qty = int.tryParse(row.qtyCtrl.text.trim()) ?? 0;
      if (key.isEmpty || qty <= 0) continue;
      final existing = map[key];
      if (existing != null) {
        map[key] = existing.copyWith(qty: existing.qty + qty);
      } else {
        map[key] = RecipeIngredient(
          key: key,
          name: row.nameCtrl.text.trim(),
          qty: qty,
          unit: row.unit,
        );
      }
    }
    if (map.isEmpty) return;

    final recipe = Recipe(
      id: widget.existingRecipe?.id ??
          'rec_${DateTime.now().millisecondsSinceEpoch}',
      name: _titleCtrl.text.trim(),
      category: _category,
      prepMinutes: int.tryParse(_prepCtrl.text.trim()) ?? 15,
      description: _descCtrl.text.trim(),
      ingredients: map,
    );

    widget.controller.upsertRecipe(recipe);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pantrySuggestions = widget.controller.pantryItems.values.take(6).toList();

    return AlertDialog(
      title: Text(
        widget.existingRecipe != null ? 'Edit Resep' : 'Buat Resep Baru',
      ),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Resep *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Kategori'),
                        items: [
                          for (final c in _recipeCategories)
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 140,
                      child: TextFormField(
                        controller: _prepCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration:
                            const InputDecoration(labelText: 'Durasi (menit)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Komposisi Bahan (Multiset R)',
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _addIngredientRow(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah Baris'),
                    ),
                  ],
                ),
                if (pantrySuggestions.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final p in pantrySuggestions)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.add_rounded, size: 14),
                          label: Text(p.name, style: const TextStyle(fontSize: 11.5)),
                          onPressed: () => _addIngredientRow(p),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                for (var i = 0; i < _rows.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: TextFormField(
                            controller: _rows[i].nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Bahan',
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Isi' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _rows[i].qtyCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(labelText: 'Jml'),
                            validator: (v) =>
                                ((int.tryParse(v ?? '') ?? 0) <= 0) ? '>0' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            initialValue: _rows[i].unit,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Unit'),
                            items: [
                              for (final u in CommonUnits.all)
                                DropdownMenuItem(value: u, child: Text(u)),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _rows[i].unit = v);
                            },
                          ),
                        ),
                        IconButton(
                          onPressed:
                              _rows.length > 1 ? () => _removeRow(i) : null,
                          tooltip: 'Hapus baris bahan',
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_rounded, size: 18),
          label: const Text('Simpan Resep'),
        ),
      ],
    );
  }
}
