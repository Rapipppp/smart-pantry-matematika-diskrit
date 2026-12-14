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

/// Layar Modul 1: Stok Dapur (di balik layar: Pantry Multiset S).
class PantryScreen extends StatelessWidget {
  const PantryScreen({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  int _smartStepForUnit(String unit) {
    final u = unit.toLowerCase();
    if (u == 'gram' || u == 'ml') return 50;
    return 1;
  }

  void _openAddOrEditDialog(BuildContext context, {PantryItem? existing}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _PantryItemFormDialog(
        controller: controller,
        existingItem: existing,
      ),
    );
  }

  void _confirmClearPantry(BuildContext context) {
    if (controller.isPantryEmptySet) return;
    final backup = controller.clearAllPantry();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false,
        content: const Text(
          'Semua stok dapur sudah dikosongkan.',
        ),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () =>
              controller.restorePantrySnapshot(backup, reason: 'Undo Kosongkan'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final labels = controller.elementLabels;
    final academic = context.isAcademicMode;

    final readyRecipesCount = controller.recipes
        .where((r) => controller.evaluateRecipe(r).status == RecipeMatchStatus.ready)
        .length;

    final selectedCat = controller.selectedPantryCategory;
    final filteredSet = controller.categoryFilteredPantrySet;
    final setBuilderExpr = selectedCat == 'Semua'
        ? 'S = {x | x adalah bahan tersedia di dapur} = ${DiscreteMathEngine.formatSetNotation(controller.pantrySupportSet, labels: labels)}'
        : 'S_$selectedCat = {x ∈ S | kategori(x) = "$selectedCat"} = ${DiscreteMathEngine.formatSetNotation(filteredSet, labels: labels)}';

    final visibleItems = controller.visiblePantryItems;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        // Header & CTA Utama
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
                  'Stok Dapur',
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Catat bahan makanan yang kamu punya beserta jumlahnya.',
                  style: context.textTheme.bodyMedium?.copyWith(color: sp.mutedText),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (!controller.isPantryEmptySet)
                  OutlinedButton.icon(
                    onPressed: () => _confirmClearPantry(context),
                    icon: Icon(Icons.layers_clear_rounded, size: 18, color: scheme.error),
                    label: const Text('Kosongkan Stok'),
                  ),
                FilledButton.icon(
                  onPressed: () => _openAddOrEditDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('Tambah Bahan'),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Kartu ringkasan (FR-1.3 v1.1): angka bersih + label singkat.
        // Notasi |S|, ∑ m(x), dst. hanya muncul saat Mode Akademik aktif.
        OperationalStatStrip(
          items: [
            OperationalStatItem(
              label: 'Jenis Bahan',
              value: '${controller.pantryUniqueCardinality}',
              mathSymbol: '|S|',
              icon: Icons.category_rounded,
              accentColor:
                  controller.isPantryEmptySet ? sp.disjointFg : scheme.primary,
            ),
            OperationalStatItem(
              label: 'Total Unit Stok',
              value: AppFormatters.number(controller.pantryTotalMultiplicity),
              mathSymbol: '∑ m(x)',
              icon: Icons.inventory_2_rounded,
              accentColor: sp.culinaryAccent,
            ),
            OperationalStatItem(
              label: 'Resep Siap Masak',
              value: '$readyRecipesCount',
              mathSymbol: 'R ⊆ₘ S',
              icon: Icons.restaurant_rounded,
              accentColor: sp.readyFg,
            ),
            OperationalStatItem(
              label: 'Bahan Ditampilkan',
              value: '${visibleItems.length}',
              mathSymbol: '|S_K|',
              icon: Icons.filter_alt_rounded,
              accentColor: sp.mathFg,
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Panel "Lihat Logika Matematika" — hanya saat Mode Akademik aktif.
        if (academic) ...[
        CollapsibleMathPanel(
          moduleTitle: 'Inventaris Pantry Multiset',
          conceptBadges: const [
            'Himpunan & Penyajian',
            'Kardinalitas |S|',
            'Himpunan Kosong ∅',
            'Multiset m(x)',
            'Set<String> O(1)',
          ],
          equations: [
            MathEquationRowData(
              label: 'Representasi Multiset S Aktual',
              expression:
                  'S = ${DiscreteMathEngine.formatMultisetNotation(controller.pantryMultiset, labels: labels)}',
              explanation:
                  'Setiap elemen memiliki multiplisitas bilangan bulat non-negatif m_S(x) > 0.',
            ),
            MathEquationRowData(
              label: 'Himpunan Dasar / Support Set supp(S)',
              expression:
                  'supp(S) = ${DiscreteMathEngine.formatSetNotation(controller.pantrySupportSet, labels: labels)}',
              explanation:
                  'Kardinalitas |S| = ${controller.pantryUniqueCardinality}, Total Multiplisitas ∑m_S(x) = ${controller.pantryTotalMultiplicity}.',
            ),
            MathEquationRowData(
              label: 'Notasi Pembentuk Himpunan (Filter Kategori Aktif)',
              expression: setBuilderExpr,
            ),
          ],
          dartSnippet: '''
// Struktur data bawaan Dart untuk keunikan elemen O(1):
final Map<String, int> pantryMultiset = controller.pantryMultiset;
final Set<String> supportSet = pantryMultiset.keys.toSet(); // |S| = ${controller.pantryUniqueCardinality}
final bool isEmptySet = supportSet.isEmpty; // ${controller.isPantryEmptySet}

// Penggabungan otomatis nama bahan case-insensitive (FR-1.2):
final String key = DiscreteMathEngine.normalizeKey(inputName);
pantryMultiset[key] = (pantryMultiset[key] ?? 0) + addedQty;''',
        ),
        const SizedBox(height: 16),
        ],

        // Pencarian & Filter Kategori
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: controller.setPantrySearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama bahan atau kategori...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: controller.pantrySearchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Bersihkan pencarian',
                            onPressed: () => controller.setPantrySearchQuery(''),
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in ['Semua', ...IngredientCategories.all])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected: selectedCat == cat,
                            label: Text(cat),
                            avatar: cat == 'Semua'
                                ? null
                                : Icon(
                                    IngredientCategories.iconFor(cat),
                                    size: 16,
                                  ),
                            onSelected: (_) =>
                                controller.setSelectedPantryCategory(cat),
                          ),
                        ),
                    ],
                  ),
                ),
                if (academic) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: sp.subtleSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    setBuilderExpr,
                    style: AppTheme.mathStyle(
                      context,
                      fontSize: 12,
                      color: sp.mutedText,
                    ),
                  ),
                ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Empty state (di balik layar: S = ∅) atau Daftar Bahan
        if (controller.isPantryEmptySet)
          GuidedEmptyState(
            icon: Icons.inbox_rounded,
            mathBadge: 'S = ∅  |  |S| = 0  |  ∑ m(x) = 0',
            title: 'Stok dapur masih kosong',
            description:
                'Belum ada bahan yang tercatat. Tambahkan bahan pertamamu, '
                'atau muat data contoh untuk langsung mencoba.',
            primaryActionLabel: 'Tambah Bahan Pertama',
            onPrimaryAction: () => _openAddOrEditDialog(context),
            secondaryActionLabel: 'Muat Data Contoh',
            onSecondaryAction: () => controller.loadSampleData(),
          )
        else if (visibleItems.isEmpty)
          GuidedEmptyState(
            icon: Icons.filter_list_off_rounded,
            mathBadge: 'S_filter = ∅',
            title: 'Bahan tidak ditemukan',
            description:
                'Tidak ada bahan yang cocok dengan pencarian atau kategori ini.',
            primaryActionLabel: 'Tampilkan Semua Bahan',
            onPrimaryAction: () {
              controller.setSelectedPantryCategory('Semua');
              controller.setPantrySearchQuery('');
            },
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 820
                  ? 2
                  : 1;
              if (cols == 1) {
                return Column(
                  children: [
                    for (final item in visibleItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildPantryItemCard(context, item),
                      ),
                  ],
                );
              }
              final rows = <Widget>[];
              for (var i = 0; i < visibleItems.length; i += 2) {
                final first = visibleItems[i];
                final second =
                    i + 1 < visibleItems.length ? visibleItems[i + 1] : null;
                rows.add(
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPantryItemCard(context, first)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: second != null
                              ? _buildPantryItemCard(context, second)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Column(children: rows);
            },
          ),
      ],
    );
  }

  Widget _buildPantryItemCard(BuildContext context, PantryItem item) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final step = _smartStepForUnit(item.unit);
    final academic = context.isAcademicMode;

    return Card(
      key: ValueKey('pantry-${item.key}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(11),
              ),
              child: ExcludeSemantics(
                child: Icon(
                  IngredientCategories.iconFor(item.category),
                  color: scheme.primary,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.category,
                        style: context.textTheme.bodySmall,
                      ),
                      if (academic)
                        Text(
                          'm(${item.key}) = ${item.qty}',
                          style: AppTheme.mathStyle(
                            context,
                            fontSize: 11.5,
                            color: sp.mathFg,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            QuantityStepper(
              quantity: item.qty,
              unit: item.unit,
              step: step,
              onDecrement: () => controller.adjustPantryQuantity(item.key, -step),
              onIncrement: () => controller.adjustPantryQuantity(item.key, step),
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              tooltip: 'Opsi ${item.name}',
              onSelected: (action) {
                if (action == 'edit') {
                  _openAddOrEditDialog(context, existing: item);
                } else if (action == 'delete') {
                  controller.removePantryItem(item.key);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Ubah Nama / Jumlah'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Hapus dari Stok'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog tambah/ubah bahan; nama yang sama (tanpa membedakan huruf besar/kecil)
/// otomatis digabung ke stok yang ada (FR-1.2).
class _PantryItemFormDialog extends StatefulWidget {
  const _PantryItemFormDialog({
    required this.controller,
    this.existingItem,
  });

  final PantryController controller;
  final PantryItem? existingItem;

  @override
  State<_PantryItemFormDialog> createState() => _PantryItemFormDialogState();
}

class _PantryItemFormDialogState extends State<_PantryItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late String _unit;
  late String _category;
  String _previewNormalizedKey = '';

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _qtyCtrl = TextEditingController(text: item != null ? '${item.qty}' : '1');
    _unit = item?.unit ?? CommonUnits.all.first;
    _category = item?.category ?? IngredientCategories.protein;
    _previewNormalizedKey = DiscreteMathEngine.normalizeKey(_nameCtrl.text);
    _nameCtrl.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final norm = DiscreteMathEngine.normalizeKey(_nameCtrl.text);
    if (norm != _previewNormalizedKey) {
      setState(() {
        _previewNormalizedKey = norm;
        final existing = widget.controller.pantryItems[norm];
        if (!_isEditing && existing != null) {
          _unit = existing.unit;
          _category = existing.category;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onNameChanged);
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final qty = int.parse(_qtyCtrl.text.trim());

    if (_isEditing) {
      widget.controller.updatePantryItem(
        oldKey: widget.existingItem!.key,
        newRawName: _nameCtrl.text,
        newQty: qty,
        newUnit: _unit,
        newCategory: _category,
      );
      Navigator.of(context).pop();
      return;
    }

    final merged = widget.controller.addOrMergePantryItem(
      rawName: _nameCtrl.text,
      qty: qty,
      unit: _unit,
      category: _category,
    );
    Navigator.of(context).pop();
    if (merged) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok "${_nameCtrl.text.trim()}" sudah ada — jumlahnya ditambah +$qty $_unit.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final existingDuplicate =
        !_isEditing && _previewNormalizedKey.isNotEmpty
            ? widget.controller.pantryItems[_previewNormalizedKey]
            : null;

    return AlertDialog(
      title: Text(_isEditing ? 'Ubah Bahan' : 'Tambah Bahan'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bahan *',
                    hintText: 'Misal: Telur, Tepung Terigu, Susu Cair',
                  ),
                  validator: (v) {
                    if (v == null || DiscreteMathEngine.normalizeKey(v).isEmpty) {
                      return 'Masukkan nama bahan yang valid.';
                    }
                    return null;
                  },
                ),
                if (existingDuplicate != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: sp.mathBg,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: sp.mathBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.merge_type_rounded, color: sp.mathFg, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '"${existingDuplicate.name}" sudah ada di stok (${existingDuplicate.qty} ${existingDuplicate.unit}). '
                            'Jumlah yang kamu isi akan ditambahkan ke stok tersebut.',
                            style: TextStyle(fontSize: 12, color: sp.mathFg),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: existingDuplicate != null
                              ? 'Tambahan Jumlah *'
                              : 'Jumlah *',
                        ),
                        validator: (v) {
                          final parsed = int.tryParse(v ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Wajib > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: CommonUnits.all.contains(_unit)
                            ? _unit
                            : CommonUnits.all.first,
                        decoration: const InputDecoration(labelText: 'Satuan'),
                        items: [
                          for (final u in CommonUnits.all)
                            DropdownMenuItem(value: u, child: Text(u)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _unit = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: IngredientCategories.all.contains(_category)
                      ? _category
                      : IngredientCategories.minumanLainnya,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final c in IngredientCategories.all)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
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
          onPressed: _submit,
          icon: Icon(
            existingDuplicate != null ? Icons.merge_rounded : Icons.check_rounded,
            size: 18,
          ),
          label: Text(
            _isEditing
                ? 'Simpan Perubahan'
                : (existingDuplicate != null ? 'Tambahkan ke Stok' : 'Tambah Bahan'),
          ),
        ),
      ],
    );
  }
}
