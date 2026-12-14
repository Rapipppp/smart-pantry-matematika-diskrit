import 'package:flutter/material.dart';

import '../core/math_engine.dart';
import '../models/pantry_models.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import 'academic_mode_scope.dart';
import 'common_widgets.dart';

enum VennOperationMode {
  symmetricDiff, // R₁ ⊕ R₂
  intersection,  // R₁ ∩ R₂
  union,         // R₁ ∪ R₂
  diffAB,        // R₁ \ R₂
}

/// Kartu interaktif "Bandingkan 2 Resep" (FR-2.4) dengan visualisasi Diagram Venn,
/// Beda Setangkup (R₁ ⊕ R₂), serta deteksi Himpunan Sama (A = B) & Ekuivalen (|A| = |B|).
class VennComparatorCard extends StatefulWidget {
  const VennComparatorCard({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  @override
  State<VennComparatorCard> createState() => _VennComparatorCardState();
}

class _VennComparatorCardState extends State<VennComparatorCard> {
  VennOperationMode _opMode = VennOperationMode.symmetricDiff;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final recipes = ctrl.recipes;
    if (recipes.isEmpty) return const SizedBox.shrink();

    final sp = context.spColors;
    final scheme = context.colorScheme;
    final labels = ctrl.elementLabels;
    final academic = context.isAcademicMode;

    final recA = recipes.firstWhere(
      (r) => r.id == ctrl.compareRecipeAId,
      orElse: () => recipes.first,
    );
    final recB = recipes.firstWhere(
      (r) => r.id == ctrl.compareRecipeBId,
      orElse: () => recipes.length > 1 ? recipes[1] : recipes.first,
    );

    final cmp = DiscreteMathEngine.compareTwoRecipes(recA.multiset, recB.multiset);

    final (String opTitle, String opNotation, Set<String> activeSet) = switch (_opMode) {
      VennOperationMode.symmetricDiff => (
          academic
              ? 'Beda Setangkup (Perbedaan Bahan Unik)'
              : 'Bahan yang Berbeda',
          'R₁ ⊕ R₂ = (R₁ \\ R₂) ∪ (R₂ \\ R₁)',
          cmp.symmetricDiffSet,
        ),
      VennOperationMode.intersection => (
          academic
              ? 'Irisan (Bahan Sama di Kedua Resep)'
              : 'Bahan yang Sama',
          'R₁ ∩ R₂',
          cmp.intersectionSet,
        ),
      VennOperationMode.union => (
          academic
              ? 'Gabungan (Total Variasi Bahan Kedua Resep)'
              : 'Semua Bahan Gabungan',
          'R₁ ∪ R₂',
          cmp.unionSet,
        ),
      VennOperationMode.diffAB => (
          academic
              ? 'Selisih (Hanya di Resep Pertama)'
              : 'Hanya di ${recA.name}',
          'R₁ \\ R₂',
          cmp.onlyASet,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows_rounded, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        academic
                            ? 'Komparator 2 Resep & Diagram Venn Interaktif'
                            : 'Bandingkan 2 Resep',
                        style: context.textTheme.titleMedium,
                      ),
                      Text(
                        academic
                            ? 'Analisis Beda Setangkup (R₁ ⊕ R₂), Himpunan Sama (A = B), dan Ekuivalensi (|A| = |B|)'
                            : 'Lihat bahan yang sama-sama dipakai dan bahan yang berbeda antara dua resep.',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pemilih Resep R₁ dan R₂
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 560;
                final dropA = _RecipeDropdown(
                  label: academic ? 'Himpunan Resep R₁' : 'Resep Pertama',
                  value: recA.id,
                  recipes: recipes,
                  accentColor: scheme.primary,
                  academic: academic,
                  onChanged: (id) => ctrl.setCompareRecipes(recipeAId: id),
                );
                final dropB = _RecipeDropdown(
                  label: academic ? 'Himpunan Resep R₂' : 'Resep Kedua',
                  value: recB.id,
                  recipes: recipes,
                  accentColor: sp.culinaryAccent,
                  academic: academic,
                  onChanged: (id) => ctrl.setCompareRecipes(recipeBId: id),
                );
                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: dropA),
                      const SizedBox(width: 12),
                      Expanded(child: dropB),
                    ],
                  );
                }
                return Column(
                  children: [
                    dropA,
                    const SizedBox(height: 10),
                    dropB,
                  ],
                );
              },
            ),

            const SizedBox(height: 14),

            // Status Relasi Himpunan (Sama, Ekuivalen, Saling Lepas)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _RelationBadge(
                  label: academic
                      ? (cmp.areEqualSets
                          ? 'Himpunan Sama: R₁ = R₂'
                          : 'Tidak Sama: R₁ ≠ R₂')
                      : (cmp.areEqualSets
                          ? 'Komposisi bahan persis sama'
                          : 'Komposisi bahan berbeda'),
                  isActive: cmp.areEqualSets,
                  activeColor: sp.readyFg,
                  activeBg: sp.readyBg,
                  activeBorder: sp.readyBorder,
                ),
                _RelationBadge(
                  label: academic
                      ? (cmp.areEquivalentSets
                          ? 'Ekuivalen: |R₁| = |R₂| = ${cmp.setA.length}'
                          : 'Tak Ekuivalen: |R₁|=${cmp.setA.length} ≠ |R₂|=${cmp.setB.length}')
                      : (cmp.areEquivalentSets
                          ? 'Sama-sama ${cmp.setA.length} bahan'
                          : '${cmp.setA.length} bahan vs ${cmp.setB.length} bahan'),
                  isActive: cmp.areEquivalentSets,
                  activeColor: sp.mathFg,
                  activeBg: sp.mathBg,
                  activeBorder: sp.mathBorder,
                ),
                _RelationBadge(
                  label: academic
                      ? (cmp.areDisjointSets
                          ? 'Saling Lepas: R₁ ∩ R₂ = ∅'
                          : 'Beririsan: |R₁ ∩ R₂| = ${cmp.intersectionSet.length}')
                      : (cmp.areDisjointSets
                          ? 'Tidak ada bahan yang sama'
                          : '${cmp.intersectionSet.length} bahan dipakai bersama'),
                  isActive: cmp.areDisjointSets,
                  activeColor: sp.partialFg,
                  activeBg: sp.partialBg,
                  activeBorder: sp.partialBorder,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Pemilih Mode Operasi Diagram Venn
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<VennOperationMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: VennOperationMode.symmetricDiff,
                    label: Text(
                      academic ? 'Beda Setangkup (R₁ ⊕ R₂)' : 'Bahan Berbeda',
                    ),
                  ),
                  ButtonSegment(
                    value: VennOperationMode.intersection,
                    label: Text(
                      academic ? 'Irisan (R₁ ∩ R₂)' : 'Bahan Sama',
                    ),
                  ),
                  ButtonSegment(
                    value: VennOperationMode.union,
                    label: Text(
                      academic ? 'Gabungan (R₁ ∪ R₂)' : 'Semua Bahan',
                    ),
                  ),
                  ButtonSegment(
                    value: VennOperationMode.diffAB,
                    label: Text(
                      academic ? 'Selisih (R₁ \\ R₂)' : 'Hanya Resep 1',
                    ),
                  ),
                ],
                selected: {_opMode},
                onSelectionChanged: (s) => setState(() => _opMode = s.first),
              ),
            ),

            const SizedBox(height: 16),

            // Visualisasi Diagram Venn + Daftar Elemen Hasil
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;
                final vennCanvas = Container(
                  height: 185,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sp.subtleSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sp.cardBorder),
                  ),
                  child: Semantics(
                    label:
                        'Perbandingan visual antara ${recA.name} dan ${recB.name}. Hanya resep 1: ${cmp.onlyASet.length}, Bahan sama: ${cmp.intersectionSet.length}, Hanya resep 2: ${cmp.onlyBSet.length}.',
                    child: CustomPaint(
                      painter: _VennDiagramPainter(
                        mode: _opMode,
                        onlyACount: cmp.onlyASet.length,
                        bothCount: cmp.intersectionSet.length,
                        onlyBCount: cmp.onlyBSet.length,
                        labelA: academic
                            ? 'R₁ (${cmp.setA.length})'
                            : 'Resep 1 (${cmp.setA.length})',
                        labelB: academic
                            ? 'R₂ (${cmp.setB.length})'
                            : 'Resep 2 (${cmp.setB.length})',
                        colorA: scheme.primary,
                        colorB: sp.culinaryAccent,
                        textColor: scheme.onSurface,
                        mutedBorder: sp.cardBorder,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                );

                final resultPanel = Container(
                  padding: const EdgeInsets.all(14),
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
                              opTitle,
                              style: context.textTheme.titleSmall,
                            ),
                          ),
                          SoftTag(
                            label: '${activeSet.length} bahan',
                            academicFormula: 'Kardinalitas = ${activeSet.length}',
                          ),
                        ],
                      ),
                      if (academic) ...[
                        const SizedBox(height: 6),
                        Text(
                          '$opNotation = ${DiscreteMathEngine.formatSetNotation(activeSet, labels: labels)}',
                          style: AppTheme.mathStyle(context, fontSize: 12.5),
                        ),
                      ],
                      const SizedBox(height: 10),
                      if (activeSet.isEmpty)
                        Text(
                          academic
                              ? 'Hasil berupa Himpunan Kosong (∅) — tidak ada elemen pada daerah ini.'
                              : 'Tidak ada bahan pada bagian ini.',
                          style: context.textTheme.bodySmall,
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final key in (activeSet.toList()..sort()))
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  DiscreteMathEngine.formatElementLabel(key, labels),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 270, child: vennCanvas),
                      const SizedBox(width: 14),
                      Expanded(child: resultPanel),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    vennCanvas,
                    const SizedBox(height: 12),
                    resultPanel,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeDropdown extends StatelessWidget {
  const _RecipeDropdown({
    required this.label,
    required this.value,
    required this.recipes,
    required this.accentColor,
    required this.academic,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<Recipe> recipes;
  final Color accentColor;
  final bool academic;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      key: ValueKey('$label-$value'),
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(Icons.menu_book_rounded, color: accentColor, size: 20),
      ),
      items: [
        for (final r in recipes)
          DropdownMenuItem(
            value: r.id,
            child: Text(
              academic
                  ? '${r.name} (|R|=${r.ingredientSet.length})'
                  : '${r.name} (${r.ingredientSet.length} bahan)',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _RelationBadge extends StatelessWidget {
  const _RelationBadge({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.activeBg,
    required this.activeBorder,
  });

  final String label;
  final bool isActive;
  final Color activeColor;
  final Color activeBg;
  final Color activeBorder;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isActive ? activeBg : sp.subtleSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isActive ? activeBorder : sp.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            size: 15,
            color: isActive ? activeColor : sp.mutedText,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isActive ? activeColor : sp.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _VennDiagramPainter extends CustomPainter {
  _VennDiagramPainter({
    required this.mode,
    required this.onlyACount,
    required this.bothCount,
    required this.onlyBCount,
    required this.labelA,
    required this.labelB,
    required this.colorA,
    required this.colorB,
    required this.textColor,
    required this.mutedBorder,
  });

  final VennOperationMode mode;
  final int onlyACount;
  final int bothCount;
  final int onlyBCount;
  final String labelA;
  final String labelB;
  final Color colorA;
  final Color colorB;
  final Color textColor;
  final Color mutedBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.54;
    final r = (size.height * 0.34).clamp(36.0, 58.0);
    final offset = r * 0.62;
    final centerA = Offset(size.width / 2 - offset, cy);
    final centerB = Offset(size.width / 2 + offset, cy);

    final pathA = Path()..addOval(Rect.fromCircle(center: centerA, radius: r));
    final pathB = Path()..addOval(Rect.fromCircle(center: centerB, radius: r));

    final pathOnlyA = Path.combine(PathOperation.difference, pathA, pathB);
    final pathOnlyB = Path.combine(PathOperation.difference, pathB, pathA);
    final pathBoth = Path.combine(PathOperation.intersect, pathA, pathB);

    final activeOnlyA = mode == VennOperationMode.symmetricDiff ||
        mode == VennOperationMode.union ||
        mode == VennOperationMode.diffAB;
    final activeBoth = mode == VennOperationMode.intersection ||
        mode == VennOperationMode.union;
    final activeOnlyB = mode == VennOperationMode.symmetricDiff ||
        mode == VennOperationMode.union;

    canvas.drawPath(
      pathOnlyA,
      Paint()
        ..color = activeOnlyA
            ? colorA.withValues(alpha: 0.28)
            : mutedBorder.withValues(alpha: 0.2),
    );
    canvas.drawPath(
      pathOnlyB,
      Paint()
        ..color = activeOnlyB
            ? colorB.withValues(alpha: 0.28)
            : mutedBorder.withValues(alpha: 0.2),
    );
    canvas.drawPath(
      pathBoth,
      Paint()
        ..color = activeBoth
            ? Color.lerp(colorA, colorB, 0.5)!.withValues(alpha: 0.42)
            : mutedBorder.withValues(alpha: 0.15),
    );

    final strokeA = Paint()
      ..color = colorA
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final strokeB = Paint()
      ..color = colorB
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(pathA, strokeA);
    canvas.drawPath(pathB, strokeB);

    _drawText(
      canvas,
      labelA,
      Offset(centerA.dx - r * 0.25, cy - r - 18),
      TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colorA),
    );
    _drawText(
      canvas,
      labelB,
      Offset(centerB.dx + r * 0.25, cy - r - 18),
      TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colorB),
    );

    _drawText(
      canvas,
      '$onlyACount',
      Offset(centerA.dx - r * 0.36, cy),
      TextStyle(
        fontSize: 16,
        fontWeight: activeOnlyA ? FontWeight.w800 : FontWeight.w500,
        color: textColor.withValues(alpha: activeOnlyA ? 1.0 : 0.45),
      ),
    );
    _drawText(
      canvas,
      '$bothCount',
      Offset(size.width / 2, cy),
      TextStyle(
        fontSize: 16,
        fontWeight: activeBoth ? FontWeight.w800 : FontWeight.w500,
        color: textColor.withValues(alpha: activeBoth ? 1.0 : 0.45),
      ),
    );
    _drawText(
      canvas,
      '$onlyBCount',
      Offset(centerB.dx + r * 0.36, cy),
      TextStyle(
        fontSize: 16,
        fontWeight: activeOnlyB ? FontWeight.w800 : FontWeight.w500,
        color: textColor.withValues(alpha: activeOnlyB ? 1.0 : 0.45),
      ),
    );
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _VennDiagramPainter oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.onlyACount != onlyACount ||
        oldDelegate.bothCount != bothCount ||
        oldDelegate.onlyBCount != onlyBCount ||
        oldDelegate.labelA != labelA ||
        oldDelegate.labelB != labelB;
  }
}
