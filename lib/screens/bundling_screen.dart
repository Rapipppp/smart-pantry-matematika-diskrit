import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/formatters.dart';
import '../core/math_engine.dart';
import '../models/pantry_models.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/academic_mode_scope.dart';
import '../widgets/common_widgets.dart';
import '../widgets/math_inspector_panel.dart';

enum BundleSortOrder {
  byCardinality,
  lowestPrice,
  highestSavings,
}

/// Layar Modul 4: Generator Paket Promo (Bundling)
/// (Di balik layar: Himpunan Kuasa P(M) dengan batas maks 10 menu => 2^10 = 1.024 kombinasi).
class BundlingScreen extends StatefulWidget {
  const BundlingScreen({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  @override
  State<BundlingScreen> createState() => _BundlingScreenState();
}

class _BundlingScreenState extends State<BundlingScreen> {
  BundleSortOrder _sortOrder = BundleSortOrder.byCardinality;
  bool _showRawPowerSetPreview = false;

  void _openAddMenuDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '18000');
    var category = 'Minuman';
    const categories = ['Minuman', 'Camilan', 'Menu Utama', 'Pastry'];

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Menu Kedai ke Katalog'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nama Menu *',
                    hintText: 'Misal: Es Cokelat Hazelnut',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Kategori Menu'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga Normal (Rp) *',
                    prefixText: 'Rp ',
                  ),
                  validator: (v) =>
                      ((int.tryParse(v ?? '') ?? 0) < 1000) ? 'Min Rp 1.000' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                widget.controller.addCafeMenuItem(
                  name: nameCtrl.text,
                  category: category,
                  price: int.parse(priceCtrl.text.trim()),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Tambah Menu'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      priceCtrl.dispose();
    });
  }

  void _toggleMenu(BuildContext context, String menuId) {
    final ok = widget.controller.toggleCafeMenuSelection(menuId);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maksimal 10 menu dapat dipilih sekaligus agar pembuatan paket promo tetap cepat.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final academic = context.isAcademicMode;

    final selectedMenus = ctrl.selectedCafeMenus;
    final n = selectedMenus.length;
    final totalSubsets = ctrl.totalPowerSetCount;
    final bundles = List<BundlePackage>.from(ctrl.generatedBundlePackages);

    switch (_sortOrder) {
      case BundleSortOrder.byCardinality:
        bundles.sort((a, b) {
          final c = a.cardinality.compareTo(b.cardinality);
          return c != 0 ? c : a.promoPrice.compareTo(b.promoPrice);
        });
      case BundleSortOrder.lowestPrice:
        bundles.sort((a, b) => a.promoPrice.compareTo(b.promoPrice));
      case BundleSortOrder.highestSavings:
        bundles.sort((a, b) => b.discountAmount.compareTo(a.discountAmount));
    }

    final menuSetLabels = {
      for (final m in ctrl.cafeMenus) m.id: m.name,
    };
    final selectedSetIds = selectedMenus.map((m) => m.id).toSet();
    final maxSlider = (n <= 1) ? 1 : n;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          'Generator Paket Promo',
                          style: context.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih beberapa menu untuk membuat variasi paket bundling lengkap dengan harga diskon otomatis.',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: sp.mutedText,
                          ),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => _openAddMenuDialog(context),
                      icon: const Icon(Icons.add_business_rounded, size: 19),
                      label: const Text('Tambah Menu Kedai'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Metrik Paket Promo (Zero-Math secara default; notasi muncul di Mode Akademik)
                OperationalStatStrip(
                  items: [
                    OperationalStatItem(
                      label: 'Menu Dipilih',
                      value: '$n / ${DiscreteMathEngine.uiMaxPowerSetItems}',
                      mathSymbol: '|M|',
                      icon: Icons.local_cafe_rounded,
                      accentColor: scheme.primary,
                    ),
                    OperationalStatItem(
                      label: 'Paket Promo Siap',
                      value: AppFormatters.number(bundles.length),
                      mathSymbol: '${ctrl.bundleMinK} ≤ |P| ≤ ${ctrl.bundleMaxK}',
                      icon: Icons.local_offer_rounded,
                      accentColor: sp.culinaryAccent,
                    ),
                    OperationalStatItem(
                      label: 'Diskon Paket',
                      value: '${ctrl.bundleDiscountPercent}%',
                      icon: Icons.percent_rounded,
                      accentColor: sp.readyFg,
                    ),
                    if (academic)
                      OperationalStatItem(
                        label: 'Total Anggota P(M)',
                        value: AppFormatters.number(totalSubsets),
                        mathSymbol: '2^$n (${ctrl.lastPowerSetElapsedMs.toStringAsFixed(2)} ms)',
                        icon: Icons.apps_rounded,
                        accentColor: sp.mathFg,
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // Panel Lipat "Lihat Logika Matematika" — hanya saat Mode Akademik aktif
                if (academic) ...[
                CollapsibleMathPanel(
                  moduleTitle: 'Himpunan Kuasa P(M) & Filter Kardinalitas',
                  conceptBadges: const [
                    'Himpunan Kuasa P(M)',
                    '|P(M)| = 2^|M|',
                    'Himpunan Kosong ∅ ∈ P(M)',
                    'Filter k_min ≤ |P| ≤ k_max',
                    'Power Set Guard O(2^n)',
                  ],
                  equations: [
                    MathEquationRowData(
                      label: 'Himpunan Menu Kandidat M',
                      expression:
                          'M = ${DiscreteMathEngine.formatSetNotation(selectedSetIds, labels: menuSetLabels)}',
                      explanation: 'Kardinalitas |M| = $n (dibatasi ≤ 10 oleh Power Set Guard).',
                    ),
                    MathEquationRowData(
                      label: 'Kardinalitas Himpunan Kuasa P(M)',
                      expression:
                          '|P(M)| = 2^|M| = 2^$n = $totalSubsets himpunan bagian (termasuk ∅ dan M sendiri)',
                    ),
                    MathEquationRowData(
                      label: 'Penyaringan Paket Promo Valid (FR-4.2)',
                      expression:
                          'P_promo = {P ∈ P(M) | P ≠ ∅ ∧ ${ctrl.bundleMinK} ≤ |P| ≤ ${ctrl.bundleMaxK}}  ⇒  |P_promo| = ${bundles.length} paket',
                      explanation:
                          'Setiap paket P diberi diskon ${ctrl.bundleDiscountPercent}% dari ∑ harga(x), x ∈ P.',
                    ),
                  ],
                  dartSnippet: '''
// Pembangkitan Himpunan Kuasa O(2^n) berbasis bitmask dengan Power Set Guard:
if (menuSet.length > 10) throw ArgumentError('Power Set Guard');
final int total = 1 << menuSet.length; // 2^$n = $totalSubsets

// Filter syarat kardinalitas paket promo (FR-4.2):
final validBundles = powerSet.where(
  (P) => P.length >= ${ctrl.bundleMinK} && P.length <= ${ctrl.bundleMaxK},
).toList(); // Menghasilkan ${bundles.length} paket''',
                ),
                const SizedBox(height: 16),
                ],

                // Konfigurasi Menu, Ukuran Paket, & Diskon
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.restaurant_menu_rounded,
                                color: scheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                academic
                                    ? '1. Pilih Anggota Himpunan Menu M (Maks 10 Item)'
                                    : '1. Pilih Menu untuk Paket Promo (Maks 10 Menu)',
                                style: context.textTheme.titleMedium,
                              ),
                            ),
                            SoftTag(
                              label: 'Maks 10 menu',
                              academicFormula: 'Guard: |M| ≤ 10',
                              tooltip:
                                  'Dibatasi maksimal 10 menu agar performa tetap cepat',
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final menu in ctrl.cafeMenus)
                              _CafeMenuSelectChip(
                                menu: menu,
                                selected:
                                    ctrl.selectedCafeMenuIds.contains(menu.id),
                                onTap: () => _toggleMenu(context, menu.id),
                                onDelete: ctrl.cafeMenus.length > 2
                                    ? () => ctrl.deleteCafeMenuItem(menu.id)
                                    : null,
                              ),
                          ],
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(),
                        ),

                        // Slider Kardinalitas & Diskon
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 680;
                            final kControl = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        academic
                                            ? '2. Ukuran Paket Promo (k_min ≤ |P| ≤ k_max)'
                                            : '2. Isi per Paket Promo',
                                        style: context.textTheme.titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SoftTag(
                                      label:
                                          '${ctrl.bundleMinK} – ${ctrl.bundleMaxK} menu',
                                      academicFormula:
                                          '${ctrl.bundleMinK} ≤ |P| ≤ ${ctrl.bundleMaxK}',
                                    ),
                                  ],
                                ),
                                if (n <= 1)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      'Pilih minimal 2 menu agar rentang ukuran paket dapat digeser.',
                                      style: context.textTheme.bodySmall,
                                    ),
                                  )
                                else
                                  RangeSlider(
                                    values: RangeValues(
                                      ctrl.bundleMinK.toDouble(),
                                      ctrl.bundleMaxK.toDouble(),
                                    ),
                                    min: 1,
                                    max: maxSlider.toDouble(),
                                    divisions: maxSlider - 1,
                                    labels: RangeLabels(
                                      'Min ${ctrl.bundleMinK}',
                                      'Maks ${ctrl.bundleMaxK}',
                                    ),
                                    onChanged: (vals) {
                                      ctrl.setBundleCardinalityRange(
                                        vals.start.round(),
                                        vals.end.round(),
                                      );
                                    },
                                  ),
                              ],
                            );

                            final discountControl = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '3. Diskon Paket Promo',
                                        style: context.textTheme.titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SoftTag(
                                      label:
                                          'Diskon ${ctrl.bundleDiscountPercent}%',
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: ctrl.bundleDiscountPercent.toDouble(),
                                  min: 5,
                                  max: 50,
                                  divisions: 9,
                                  label: '${ctrl.bundleDiscountPercent}%',
                                  onChanged: (v) =>
                                      ctrl.setBundleDiscountPercent(v.round()),
                                ),
                              ],
                            );

                            if (isWide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: kControl),
                                  const SizedBox(width: 24),
                                  Expanded(child: discountControl),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                kControl,
                                const SizedBox(height: 12),
                                discountControl,
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 8),

                        // Baris Urutan & Toggle Inspeksi Seluruh Anggota P(M) (termasuk ∅)
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Urutkan:',
                                  style: context.textTheme.bodySmall,
                                ),
                                ChoiceChip(
                                  label: Text(
                                    academic ? 'Kardinalitas |P|' : 'Jumlah Menu',
                                  ),
                                  selected: _sortOrder ==
                                      BundleSortOrder.byCardinality,
                                  onSelected: (_) => setState(() => _sortOrder =
                                      BundleSortOrder.byCardinality),
                                ),
                                ChoiceChip(
                                  label: const Text('Termurah'),
                                  selected:
                                      _sortOrder == BundleSortOrder.lowestPrice,
                                  onSelected: (_) => setState(() =>
                                      _sortOrder = BundleSortOrder.lowestPrice),
                                ),
                                ChoiceChip(
                                  label: const Text('Hemat Terbesar'),
                                  selected: _sortOrder ==
                                      BundleSortOrder.highestSavings,
                                  onSelected: (_) => setState(() => _sortOrder =
                                      BundleSortOrder.highestSavings),
                                ),
                              ],
                            ),
                            if (academic)
                              TextButton.icon(
                                onPressed: () => setState(() =>
                                    _showRawPowerSetPreview =
                                        !_showRawPowerSetPreview),
                                icon: Icon(
                                  _showRawPowerSetPreview
                                      ? Icons.visibility_off_outlined
                                      : Icons.table_rows_rounded,
                                  size: 17,
                                ),
                                label: Text(
                                  _showRawPowerSetPreview
                                      ? 'Sembunyikan Anggota Mentah P(M)'
                                      : 'Inspeksi Seluruh $totalSubsets Anggota P(M) (Termasuk ∅)',
                                ),
                              ),
                          ],
                        ),

                        if (academic && _showRawPowerSetPreview) ...[
                          const SizedBox(height: 10),
                          _RawPowerSetPreviewBox(
                            powerSet: ctrl.fullPowerSet,
                            labels: menuSetLabels,
                            minK: ctrl.bundleMinK,
                            maxK: ctrl.bundleMaxK,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Hasil Paket Bundling Ter-virtualisasi (SliverGrid / SliverList)
        if (bundles.isEmpty)
          SliverToBoxAdapter(
            child: GuidedEmptyState(
              icon: Icons.redeem_rounded,
              mathBadge: 'P_promo = ∅',
              title: 'Belum ada paket promo',
              description:
                  'Pilih minimal 1 menu di atas untuk mulai membuat variasi paket bundling.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.crossAxisExtent;
                final crossAxisCount = width >= 920
                    ? 3
                    : (width >= 580 ? 2 : 1);

                if (crossAxisCount == 1) {
                  return SliverList.builder(
                    itemCount: bundles.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BundlePromoCard(
                        bundle: bundles[index],
                        boundedHeight: false,
                      ),
                    ),
                  );
                }

                return SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 245,
                  ),
                  itemCount: bundles.length,
                  itemBuilder: (context, index) => _BundlePromoCard(
                    bundle: bundles[index],
                    boundedHeight: true,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _CafeMenuSelectChip extends StatelessWidget {
  const _CafeMenuSelectChip({
    required this.menu,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  final CafeMenuItem menu;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;

    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : sp.subtleSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? scheme.primary : sp.cardBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: selected ? scheme.primary : sp.mutedText,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      menu.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${menu.category} · ${AppFormatters.rupiah(menu.price)}',
                      style: AppTheme.tabularStyle(
                        context.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Hapus menu ${menu.name}',
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.close_rounded, size: 16, color: sp.mutedText),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BundlePromoCard extends StatelessWidget {
  const _BundlePromoCard({
    required this.bundle,
    this.boundedHeight = false,
  });

  final BundlePackage bundle;
  final bool boundedHeight;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;

    final chipsWrap = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final item in bundle.items)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: sp.subtleSurface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: sp.cardBorder),
            ),
            child: Text(
              item.name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: boundedHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: boundedHeight
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: sp.culinaryAccentBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    bundle.code,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: sp.culinaryAccent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SoftTag(
                  label: '${bundle.cardinality} menu',
                  academicFormula: '|P| = ${bundle.cardinality}',
                ),
                const Spacer(),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: sp.readyBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: sp.readyBorder),
                    ),
                    child: Text(
                      'Hemat ${bundle.discountPercent}%',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: sp.readyFg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (boundedHeight)
              Expanded(child: SingleChildScrollView(child: chipsWrap))
            else
              chipsWrap,
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: sp.subtleSurface,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppFormatters.rupiah(bundle.normalPrice),
                        style: AppTheme.tabularStyle(
                          TextStyle(
                            fontSize: 12,
                            color: sp.mutedText,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                      Text(
                        'Potongan ${AppFormatters.rupiah(bundle.discountAmount)}',
                        style: AppTheme.tabularStyle(
                          TextStyle(fontSize: 11, color: sp.readyFg),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    AppFormatters.rupiah(bundle.promoPrice),
                    style: AppTheme.tabularStyle(
                      TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RawPowerSetPreviewBox extends StatelessWidget {
  const _RawPowerSetPreviewBox({
    required this.powerSet,
    required this.labels,
    required this.minK,
    required this.maxK,
  });

  final List<Set<String>> powerSet;
  final Map<String, String> labels;
  final int minK;
  final int maxK;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final previewLimit = powerSet.length > 64 ? 64 : powerSet.length;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: sp.mathBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sp.mathBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enumerasi Anggota P(M) — Total ${powerSet.length} Himpunan Bagian '
            '${powerSet.length > previewLimit ? "(menampilkan $previewLimit pertama)" : ""}:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: sp.mathFg,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              itemCount: previewLimit,
              itemBuilder: (context, idx) {
                final subset = powerSet[idx];
                final inFilter =
                    subset.isNotEmpty && subset.length >= minK && subset.length <= maxK;
                final notation =
                    DiscreteMathEngine.formatSetNotation(subset, labels: labels);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'P_${idx + 1} (|P|=${subset.length}) = $notation ${subset.isEmpty ? "← Himpunan Kosong ∅ (dibuang)" : (inFilter ? "✓ Paket Promo" : "· Di luar rentang")}',
                    style: AppTheme.mathStyle(
                      context,
                      fontSize: 11.5,
                      fontWeight: inFilter ? FontWeight.w700 : FontWeight.w400,
                      color: inFilter
                          ? sp.readyFg
                          : sp.mathFg.withValues(alpha: 0.72),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
