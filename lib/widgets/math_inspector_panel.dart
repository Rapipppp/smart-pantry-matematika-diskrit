import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/formatters.dart';
import '../core/math_engine.dart';
import '../models/pantry_models.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import 'academic_mode_scope.dart';
import 'common_widgets.dart';

/// Item baris persamaan pada panel Lihat Logika Matematika.
class MathEquationRowData {
  const MathEquationRowData({
    required this.label,
    required this.expression,
    this.explanation,
  });

  final String label;
  final String expression;
  final String? explanation;
}

/// Panel lipat (collapsible panel) "Lihat Logika Matematika" pada setiap halaman utama.
/// PRD v1.1: hanya muncul ketika Mode Akademik diaktifkan (opt-in).
class CollapsibleMathPanel extends StatefulWidget {
  const CollapsibleMathPanel({
    super.key,
    required this.moduleTitle,
    required this.conceptBadges,
    required this.equations,
    required this.dartSnippet,
    this.initiallyExpanded = false,
  });

  final String moduleTitle;
  final List<String> conceptBadges;
  final List<MathEquationRowData> equations;
  final String dartSnippet;
  final bool initiallyExpanded;

  @override
  State<CollapsibleMathPanel> createState() => _CollapsibleMathPanelState();
}

class _CollapsibleMathPanelState extends State<CollapsibleMathPanel> {
  late bool _expanded = widget.initiallyExpanded;
  bool _showDartCode = false;

  void _copyEquations(BuildContext context) {
    final text = widget.equations
        .map((e) => '${e.label}: ${e.expression}')
        .join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notasi matematika berhasil disalin ke clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    if (!context.isAcademicMode) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: sp.mathBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sp.mathBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: sp.mathCodeBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.functions_rounded,
                        size: 19,
                        color: sp.mathFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lihat Logika Matematika — ${widget.moduleTitle}',
                          style: context.textTheme.titleSmall?.copyWith(
                            color: sp.mathFg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _expanded
                              ? 'Representasi Himpunan & Multiset real-time dari data aktif'
                              : 'Ketuk untuk membuka notasi himpunan, rumus, & tipe Set<String> Dart',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: sp.mathFg.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: sp.mathFg,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            sizeCurve: Curves.easeOutCubic,
            crossFadeState:
                _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: sp.mathBorder, height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final badge in widget.conceptBadges)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: sp.mathCodeBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  badge,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: sp.mathFg,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _showDartCode = !_showDartCode),
                        icon: Icon(
                          _showDartCode
                              ? Icons.calculate_outlined
                              : Icons.code_rounded,
                          size: 16,
                          color: sp.mathFg,
                        ),
                        label: Text(
                          _showDartCode ? 'Notasi Matematis' : 'Kode Set<String>',
                          style: TextStyle(fontSize: 12, color: sp.mathFg),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copyEquations(context),
                        tooltip: 'Salin notasi matematika',
                        icon: Icon(Icons.copy_rounded, size: 17, color: sp.mathFg),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!_showDartCode)
                    for (final eq in widget.equations)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: sp.mathCodeBg.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              eq.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: sp.mathFg,
                              ),
                            ),
                            const SizedBox(height: 3),
                            SelectableText(
                              eq.expression,
                              style: AppTheme.mathStyle(
                                context,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (eq.explanation != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                eq.explanation!,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: sp.mathFg.withValues(alpha: 0.82),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: sp.mathCodeBg,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: SelectableText(
                        widget.dartSnippet,
                        style: AppTheme.mathStyle(context, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel Math Inspector Lengkap (Mode Presentasi Akademik Dosen Penguji - Modul 5).
/// Dapat dipasang di sisi kanan layar proyektor (desktop) atau dibuka sebagai bottom sheet.
class AcademicMathInspectorSidebar extends StatefulWidget {
  const AcademicMathInspectorSidebar({
    super.key,
    required this.controller,
    this.onClose,
  });

  final PantryController controller;
  final VoidCallback? onClose;

  @override
  State<AcademicMathInspectorSidebar> createState() =>
      _AcademicMathInspectorSidebarState();
}

class _AcademicMathInspectorSidebarState
    extends State<AcademicMathInspectorSidebar> {
  int _modeIndex = 0; // 0 = Live Data, 1 = 11 Silabus, 2 = Jejak & JSON

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final ctrl = widget.controller;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          left: BorderSide(color: sp.cardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        left: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
              decoration: BoxDecoration(
                color: sp.mathBg,
                border: Border(bottom: BorderSide(color: sp.mathBorder)),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_rounded, color: sp.mathFg, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Math Inspector',
                          style: context.textTheme.titleMedium?.copyWith(
                            color: sp.mathFg,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Mode Presentasi Akademik — Matematika Diskrit',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: sp.mathFg.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onClose != null)
                    IconButton(
                      onPressed: widget.onClose,
                      tooltip: 'Tutup panel Math Inspector',
                      icon: Icon(Icons.close_rounded, color: sp.mathFg),
                    ),
                ],
              ),
            ),

            // Segmented Switcher
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Live', style: TextStyle(fontSize: 12)),
                    icon: Icon(Icons.bolt_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('11 Silabus', style: TextStyle(fontSize: 12)),
                    icon: Icon(Icons.checklist_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: 2,
                    label: Text('Log & JSON', style: TextStyle(fontSize: 12)),
                    icon: Icon(Icons.history_rounded, size: 16),
                  ),
                ],
                selected: {_modeIndex},
                onSelectionChanged: (s) => setState(() => _modeIndex = s.first),
              ),
            ),

            Expanded(
              child: switch (_modeIndex) {
                0 => _LiveContextInspectorTab(controller: ctrl),
                1 => _SyllabusCoverageTab(controller: ctrl),
                _ => _TraceAndJsonTab(controller: ctrl),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveContextInspectorTab extends StatelessWidget {
  const _LiveContextInspectorTab({required this.controller});

  final PantryController controller;

  @override
  Widget build(BuildContext context) {
    final labels = controller.elementLabels;
    final pantryNotation = DiscreteMathEngine.formatMultisetNotation(
      controller.pantryMultiset,
      labels: labels,
    );
    final pantrySetNotation = DiscreteMathEngine.formatSetNotation(
      controller.pantrySupportSet,
      labels: labels,
    );
    final allergenNotation = DiscreteMathEngine.formatSetNotation(
      controller.allergens,
      labels: labels,
    );

    // Cari resep yang sedang diinspeksi
    Recipe? inspected;
    for (final r in controller.recipes) {
      if (r.id == controller.inspectedRecipeId) {
        inspected = r;
        break;
      }
    }
    inspected ??= controller.recipes.isNotEmpty ? controller.recipes.first : null;
    final eval = inspected != null ? controller.evaluateRecipe(inspected) : null;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _InspectorCard(
          title: '1. Stok Dapur (Multiset S)',
          badge: controller.isPantryEmptySet
              ? 'S = ∅'
              : '|S| = ${controller.pantryUniqueCardinality}',
          lines: [
            'S = $pantryNotation',
            'supp(S) = $pantrySetNotation',
            'Kardinalitas jenis |S| = ${controller.pantryUniqueCardinality}',
            'Total multiplisitas ∑m_S(x) = ${controller.pantryTotalMultiplicity}',
          ],
        ),
        const SizedBox(height: 10),
        _InspectorCard(
          title: '2. Himpunan Alergen (Set A)',
          badge: '|A| = ${controller.allergens.length}',
          lines: [
            'A = $allergenNotation',
            'Syarat lolos filter: R ∩ A = ∅ (Saling Lepas)',
            'Resep tersaring alergen: ${controller.allergenBlockedCount} resep',
          ],
        ),
        if (inspected != null && eval != null) ...[
          const SizedBox(height: 10),
          _InspectorCard(
            title: '3. Evaluasi Resep: ${inspected.name}',
            badge: AppFormatters.percentage(eval.setMatchPercentage),
            lines: [
              'R = ${DiscreteMathEngine.formatMultisetNotation(inspected.multiset, labels: labels)}',
              'S ∩ R (Dimiliki) = ${DiscreteMathEngine.formatSetNotation(eval.ownedSet, labels: labels)}',
              'R \\ S (Jenis Kurang) = ${DiscreteMathEngine.formatSetNotation(eval.missingTypeSet, labels: labels)}',
              'R \\_m S (Belanja) = ${DiscreteMathEngine.formatMultisetNotation(eval.shortageMultiset, labels: labels)}',
              'Kecocokan = |S ∩ R| / |R| = ${eval.ownedSet.length}/${eval.recipeSet.length} = ${AppFormatters.percentage(eval.setMatchPercentage)}',
              'R ⊆_m S : ${eval.isMultisetSubset ? "BENAR (Siap Masak)" : "SALAH"}',
            ],
          ),
        ],
        const SizedBox(height: 10),
        _InspectorCard(
          title: '4. Meal Plan (${controller.selectedMealPlanRecipes.length} Resep)',
          badge: 'Perampatan',
          lines: [
            '⋂ R_i (Bahan Wajib) = ${DiscreteMathEngine.formatSetNotation(controller.mealPlanCoreIntersection, labels: labels)}',
            '⋃ R_i (Total Variasi) = ${DiscreteMathEngine.formatSetNotation(controller.mealPlanTotalUnion, labels: labels, maxPreview: 6)}',
            'T = ∑ R_i = ${DiscreteMathEngine.formatMultisetNotation(controller.mealPlanDemandMultiset, labels: labels, maxPreview: 5)}',
            'Belanja = T \\_m S = ${DiscreteMathEngine.formatMultisetNotation(controller.mealPlanShoppingMultiset, labels: labels, maxPreview: 5)}',
          ],
        ),
        const SizedBox(height: 10),
        _InspectorCard(
          title: '5. Power Set Bundling P(M)',
          badge: '2^${controller.selectedCafeMenuIds.length} = ${controller.totalPowerSetCount}',
          lines: [
            '|M| = ${controller.selectedCafeMenuIds.length} menu terpilih (Guard ≤ 10)',
            '|P(M)| = 2^${controller.selectedCafeMenuIds.length} = ${controller.totalPowerSetCount} himpunan bagian',
            'Filter ${controller.bundleMinK} ≤ |P| ≤ ${controller.bundleMaxK} ⇒ ${controller.generatedBundlePackages.length} paket promo',
            'Waktu komputasi: ${controller.lastPowerSetElapsedMs.toStringAsFixed(2)} ms (< 100 ms)',
          ],
        ),
      ],
    );
  }
}

class _SyllabusCoverageTab extends StatelessWidget {
  const _SyllabusCoverageTab({required this.controller});

  final PantryController controller;

  @override
  Widget build(BuildContext context) {
    final labels = controller.elementLabels;
    final dupPairs = controller.duplicateRecipeSetPairs;
    final dupInfo = dupPairs.isEmpty
        ? 'Tidak ada duplikat saat ini'
        : '${dupPairs.first.$1.name} = ${dupPairs.first.$2.name}';

    final syllabusItems = <({String title, String notation, String status, int targetTab})>[
      (
        title: '1. Himpunan & Penyajian',
        notation: 'S = {x | x ∈ Pantry}',
        status: 'Tabulasi & filter kategori aktif (${controller.pantryUniqueCardinality} elemen)',
        targetTab: 0,
      ),
      (
        title: '2. Kardinalitas',
        notation: '|S|, |R|, |P(M)|',
        status: '|S| = ${controller.pantryUniqueCardinality}, |R_koleksi| = ${controller.recipes.length}',
        targetTab: 0,
      ),
      (
        title: '3. Himpunan Kosong',
        notation: '∅',
        status: controller.isPantryEmptySet
            ? 'Aktif: Pantry saat ini S = ∅'
            : 'Terdeteksi pada resep saling lepas (S ∩ R = ∅)',
        targetTab: 0,
      ),
      (
        title: '4. Himpunan Bagian',
        notation: 'R ⊆ S & R ⊆_m S',
        status: 'Klasifikasi resep 100% Siap Masak',
        targetTab: 1,
      ),
      (
        title: '5. Himpunan Sama & Ekuivalen',
        notation: 'A = B & |A| = |B|',
        status: 'Deteksi duplikat: $dupInfo',
        targetTab: 1,
      ),
      (
        title: '6. Himpunan Saling Lepas',
        notation: 'R ∩ S = ∅ & R ∩ A = ∅',
        status: 'Filter alergen A = ${DiscreteMathEngine.formatSetNotation(controller.allergens, labels: labels)}',
        targetTab: 1,
      ),
      (
        title: '7. Operasi Himpunan',
        notation: '∪, ∩, \\, ⊕',
        status: 'Irisan bahan, selisih belanja, & Diagram Venn R₁ ⊕ R₂',
        targetTab: 1,
      ),
      (
        title: '8. Perampatan Operasi',
        notation: '⋃ R_i & ⋂ R_i',
        status: '|⋂ R_i| = ${controller.mealPlanCoreIntersection.length}, |⋃ R_i| = ${controller.mealPlanTotalUnion.length}',
        targetTab: 2,
      ),
      (
        title: '9. Himpunan Kuasa (Power Set)',
        notation: '|P(M)| = 2^|M|',
        status: '2^${controller.selectedCafeMenuIds.length} = ${controller.totalPowerSetCount} kombinasi',
        targetTab: 3,
      ),
      (
        title: '10. Multiset & Operasinya',
        notation: '∩_m, ∪_m, \\_m, +_m',
        status: 'Masak (S \\_m R) & Belanja (S +_m B) bebas stok negatif',
        targetTab: 2,
      ),
      (
        title: '11. Tipe Set Pemrograman',
        notation: 'Set<String> & Map<String, int>',
        status: 'LinkedHashSet O(1) di DiscreteMathEngine',
        targetTab: 0,
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: syllabusItems.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final item = syllabusItems[idx];
        final sp = context.spColors;
        return InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => controller.setActiveTab(item.targetTab),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: sp.subtleSurface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: sp.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 16, color: sp.readyFg),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.title,
                        style: context.textTheme.titleSmall?.copyWith(fontSize: 13),
                      ),
                    ),
                    MathFormulaChip(formula: item.notation),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item.status,
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TraceAndJsonTab extends StatelessWidget {
  const _TraceAndJsonTab({required this.controller});

  final PantryController controller;

  void _showJsonDialog(BuildContext context) {
    final pretty = const JsonEncoder.withIndent('  ').convert(
      controller.exportToPrdJson(),
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Skema Data JSON Aktual (PRD §7.1)'),
        content: SizedBox(
          width: 560,
          height: 400,
          child: SingleChildScrollView(
            child: SelectableText(
              pretty,
              style: AppTheme.mathStyle(ctx, fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: pretty));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('JSON berhasil disalin.')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Salin JSON'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final traces = controller.traceHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          child: OutlinedButton.icon(
            onPressed: () => _showJsonDialog(context),
            icon: const Icon(Icons.data_object_rounded, size: 18),
            label: const Text('Inspeksi JSON Schema (PRD §7.1)'),
          ),
        ),
        Expanded(
          child: traces.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada riwayat operasi.',
                    style: context.textTheme.bodySmall,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: traces.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final entry = traces[index];
                    return Container(
                      padding: const EdgeInsets.all(11),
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
                                  entry.title,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              Text(
                                AppFormatters.timeShort(entry.timestamp),
                                style: AppTheme.tabularStyle(
                                  context.textTheme.bodySmall?.copyWith(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          MathFormulaChip(formula: entry.conceptTag),
                          const SizedBox(height: 6),
                          SelectableText(
                            entry.formula,
                            style: AppTheme.mathStyle(context, fontSize: 12),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            entry.detail,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _InspectorCard extends StatelessWidget {
  const _InspectorCard({
    required this.title,
    required this.badge,
    required this.lines,
  });

  final String title;
  final String badge;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: sp.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sp.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(fontSize: 13),
                ),
              ),
              MathFormulaChip(formula: badge),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SelectableText(
                line,
                style: AppTheme.mathStyle(
                  context,
                  fontSize: 12,
                  color: context.colorScheme.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
