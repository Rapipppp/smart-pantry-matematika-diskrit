import 'package:flutter/material.dart';
import '../core/math_engine.dart';
import '../theme/app_theme.dart';

/// Lencana status semantik sesuai PRD §6:
/// Hijau = Siap Masak, Kuning = Kurang Sebagian, Merah = Saling Lepas / Kosong.
/// Selalu menggabungkan Ikon + Teks + Warna (WCAG: tidak hanya mengandalkan warna).
class RecipeStatusBadge extends StatelessWidget {
  const RecipeStatusBadge({
    super.key,
    required this.status,
    this.isTypeSubsetOnly = false,
    this.compact = false,
  });

  final RecipeMatchStatus status;
  final bool isTypeSubsetOnly;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final (Color bg, Color border, Color fg, IconData icon, String label) =
        switch (status) {
      RecipeMatchStatus.ready => (
          sp.readyBg,
          sp.readyBorder,
          sp.readyFg,
          Icons.check_circle_rounded,
          compact ? 'Siap Masak' : 'Siap Masak (R ⊆ₘ S)',
        ),
      RecipeMatchStatus.partial => (
          sp.partialBg,
          sp.partialBorder,
          sp.partialFg,
          Icons.timelapse_rounded,
          compact
              ? 'Kurang Sebagian'
              : (isTypeSubsetOnly
                  ? 'Kurang Takaran (R ⊆ S, R ⊈ₘ S)'
                  : 'Kurang Sebagian (R ∩ S ≠ ∅)'),
        ),
      RecipeMatchStatus.disjoint => (
          sp.disjointBg,
          sp.disjointBorder,
          sp.disjointFg,
          Icons.do_not_disturb_on_rounded,
          compact ? 'Saling Lepas' : 'Saling Lepas (R ∩ S = ∅)',
        ),
    };

    return Semantics(
      label: 'Status kecocokan resep: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: compact ? 14 : 16, color: fg),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lencana rumus/konsep matematika ringkas.
class MathFormulaChip extends StatelessWidget {
  const MathFormulaChip({
    super.key,
    required this.formula,
    this.tooltip,
  });

  final String formula;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: sp.mathBg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: sp.mathBorder),
      ),
      child: Text(
        formula,
        style: AppTheme.mathStyle(
          context,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sp.mathFg,
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: badge);
    }
    return badge;
  }
}

/// Indikator metrik operasional dengan angka tabular bebas jitter.
class OperationalStatStrip extends StatelessWidget {
  const OperationalStatStrip({
    super.key,
    required this.items,
  });

  final List<OperationalStatItem> items;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sp.cardBorder),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 12,
        children: [
          for (var i = 0; i < items.length; i++)
            _StatCell(item: items[i]),
        ],
      ),
    );
  }
}

class OperationalStatItem {
  const OperationalStatItem({
    required this.label,
    required this.value,
    required this.mathSymbol,
    required this.icon,
    this.accentColor,
  });

  final String label;
  final String value;
  final String mathSymbol;
  final IconData icon;
  final Color? accentColor;
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.item});

  final OperationalStatItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final sp = context.spColors;
    final color = item.accentColor ?? scheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: ExcludeSemantics(
            child: Icon(item.icon, size: 20, color: color),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    item.value,
                    style: AppTheme.tabularStyle(
                      context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Text(
                    item.mathSymbol,
                    style: AppTheme.mathStyle(
                      context,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: sp.mathFg,
                    ),
                  ),
                ],
              ),
              Text(
                item.label,
                style: context.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kontrol stepper kuantitas dengan target sentuh >= 44x44dp dan angka tabular.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.unit,
    required this.onDecrement,
    required this.onIncrement,
    this.step = 1,
  });

  final int quantity;
  final String unit;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final int step;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final sp = context.spColors;

    return Container(
      decoration: BoxDecoration(
        color: sp.subtleSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sp.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrement,
            tooltip: 'Kurangi $step $unit',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Icon(
              quantity <= step ? Icons.delete_outline_rounded : Icons.remove_rounded,
              size: 18,
              color: quantity <= step ? scheme.error : scheme.onSurface,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$quantity',
                  style: AppTheme.tabularStyle(
                    context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  unit,
                  style: context.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            tooltip: 'Tambah $step $unit',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Icon(
              Icons.add_rounded,
              size: 18,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan Empty State edukatif (termasuk Himpunan Kosong ∅ sesuai FR-1.3).
class GuidedEmptyState extends StatelessWidget {
  const GuidedEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.mathBadge,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? mathBadge;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: sp.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: sp.disjointBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: sp.disjointBorder),
                ),
                child: ExcludeSemantics(
                  child: Icon(icon, size: 28, color: sp.disjointFg),
                ),
              ),
              if (mathBadge != null) ...[
                const SizedBox(height: 12),
                MathFormulaChip(formula: mathBadge!),
              ],
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: sp.mutedText,
                ),
              ),
              if (primaryActionLabel != null || secondaryActionLabel != null) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    if (primaryActionLabel != null && onPrimaryAction != null)
                      FilledButton.icon(
                        onPressed: onPrimaryAction,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(primaryActionLabel!),
                      ),
                    if (secondaryActionLabel != null && onSecondaryAction != null)
                      OutlinedButton.icon(
                        onPressed: onSecondaryAction,
                        icon: const Icon(Icons.dataset_rounded, size: 18),
                        label: Text(secondaryActionLabel!),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
