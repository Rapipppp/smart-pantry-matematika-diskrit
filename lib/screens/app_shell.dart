import 'package:flutter/material.dart';

import '../core/math_engine.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/math_inspector_panel.dart';
import 'bundling_screen.dart';
import 'meal_planner_screen.dart';
import 'pantry_screen.dart';
import 'recipes_screen.dart';

/// Metadata navigasi utama (PRD v1.1 §2 — Zero-Math UI Policy).
/// `mathTag` hanya ditampilkan ketika Mode Akademik aktif.
const _navItems = <({
  String title,
  String shortTitle,
  String subtitle,
  String mathTag,
  IconData icon,
  IconData outlinedIcon,
})>[
  (
    title: 'Stok Dapur',
    shortTitle: 'Stok',
    subtitle: 'Kelola bahan & jumlah',
    mathTag: 'Multiset S',
    icon: Icons.inventory_2_rounded,
    outlinedIcon: Icons.inventory_2_outlined,
  ),
  (
    title: 'Resep & Alergen',
    shortTitle: 'Resep',
    subtitle: 'Cari & bandingkan menu',
    mathTag: 'R ⊆ₘ S · R₁ ⊕ R₂',
    icon: Icons.menu_book_rounded,
    outlinedIcon: Icons.menu_book_outlined,
  ),
  (
    title: 'Rencana Makan',
    shortTitle: 'Rencana',
    subtitle: 'Jadwal & daftar belanja',
    mathTag: '⋂ Rᵢ · T \\ₘ S',
    icon: Icons.shopping_cart_rounded,
    outlinedIcon: Icons.shopping_cart_outlined,
  ),
  (
    title: 'Paket Promo',
    shortTitle: 'Promo',
    subtitle: 'Buat kombinasi bundling',
    mathTag: 'Power Set P(M)',
    icon: Icons.local_offer_rounded,
    outlinedIcon: Icons.local_offer_outlined,
  ),
];

/// App Shell Adaptif:
/// - Desktop/Proyektor (>= 1080px): Sidebar Kiri + Workspace Utama
///   (+ Docked Math Inspector Kanan jika Mode Akademik aktif)
/// - Tablet (640px - 1079px): NavigationRail + AppBar
/// - Mobile (< 640px): AppBar + Bottom NavigationBar (4 item)
class SmartPantryAppShell extends StatelessWidget {
  const SmartPantryAppShell({
    super.key,
    required this.controller,
  });

  final PantryController controller;

  void _openMobileMathInspector(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.88,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => AcademicMathInspectorSidebar(
              controller: controller,
              onClose: () => Navigator.of(ctx).pop(),
            ),
          ),
        ),
      ),
    );
  }

  void _openCreatorsDialog(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    const members = <({String name, String nim})>[
      (name: 'Rafif Abrar', nim: 'D1041251126'),
      (name: 'Richy Triyono', nim: 'D1041251138'),
      (name: 'Kevin Kong', nim: 'D1041251144'),
    ];

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.groups_rounded,
                color: scheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('PEMBUAT'),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sp.cardBorder),
                ),
                child: Text(
                  'Matematika Diskrit E',
                  style: context.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Anggota :',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < members.length; i++) ...[
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(
                    bottom: i == members.length - 1 ? 0 : 8,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: sp.subtleSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: sp.cardBorder),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.primary,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: scheme.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${members[i].name} - ${members[i].nim}',
                          style: AppTheme.tabularStyle(
                            context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _confirmLoadSampleData(BuildContext context) {
    controller.loadSampleData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Data contoh berhasil dimuat: stok dapur, 10 resep, daftar pantangan, dan menu kedai.',
        ),
      ),
    );
  }

  void _toggleAcademicMode(BuildContext context, bool enabled) {
    controller.setAcademicMode(enabled);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? 'Mode Akademik aktif — Math Inspector & logika matematika ditampilkan.'
                : 'Mode Akademik dimatikan — tampilan kembali bersih.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _buildActiveScreen() {
    return switch (controller.activeTabIndex) {
      0 => PantryScreen(
          key: const ValueKey('screen-pantry'),
          controller: controller,
        ),
      1 => RecipesScreen(
          key: const ValueKey('screen-recipes'),
          controller: controller,
        ),
      2 => MealPlannerScreen(
          key: const ValueKey('screen-meal-planner'),
          controller: controller,
        ),
      _ => BundlingScreen(
          key: const ValueKey('screen-bundling'),
          controller: controller,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final academic = controller.isAcademicMode;

    final readyCount = controller.recipes
        .where((r) {
          final e = controller.evaluateRecipe(r);
          return e.status == RecipeMatchStatus.ready && e.isAllergenSafe;
        })
        .length;
    final shoppingCount = controller.mealPlanShoppingMultiset.length;
    final bundleCount = controller.generatedBundlePackages.length;

    final badges = <String>[
      '${controller.pantryUniqueCardinality}',
      '$readyCount siap',
      '$shoppingCount beli',
      '$bundleCount paket',
    ];
    final compactBadgeCounts = <int>[
      controller.pantryUniqueCardinality,
      readyCount,
      shoppingCount,
      bundleCount,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1080;
        final isTablet =
            constraints.maxWidth >= 640 && constraints.maxWidth < 1080;

        final animatedBody = AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 170),
          switchInCurve: Curves.easeOutCubic,
          child: _buildActiveScreen(),
        );

        if (isDesktop) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  _DesktopSidebar(
                    controller: controller,
                    badges: badges,
                    onLoadSampleData: () => _confirmLoadSampleData(context),
                    onAcademicModeChanged: (v) =>
                        _toggleAcademicMode(context, v),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        _DesktopTopToolbar(
                          controller: controller,
                          onShowCreators: () => _openCreatorsDialog(context),
                        ),
                        Expanded(child: animatedBody),
                      ],
                    ),
                  ),
                  if (academic && controller.isDesktopInspectorOpen)
                    SizedBox(
                      width: 365,
                      child: AcademicMathInspectorSidebar(
                        controller: controller,
                        onClose: controller.toggleDesktopInspector,
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        // Tablet & Mobile AppBar
        final appBar = AppBar(
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.kitchen_rounded,
                  color: scheme.onPrimary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Smart Pantry',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Dapur & Paket Menu',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () => _openCreatorsDialog(context),
              icon: const Icon(Icons.groups_rounded, size: 17),
              label: const Text('PEMBUAT'),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
            if (academic)
              IconButton(
                onPressed: () => _openMobileMathInspector(context),
                tooltip: 'Buka Math Inspector',
                icon: Icon(Icons.functions_rounded, color: sp.mathFg),
              ),
            IconButton(
              onPressed: controller.toggleThemeMode,
              tooltip: controller.themeMode == ThemeMode.dark
                  ? 'Beralih ke Mode Terang'
                  : 'Beralih ke Mode Gelap',
              icon: Icon(
                controller.themeMode == ThemeMode.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Pengaturan',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'sample') _confirmLoadSampleData(context);
                if (value == 'academic') {
                  _toggleAcademicMode(context, !controller.isAcademicMode);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'sample',
                  child: Row(
                    children: [
                      Icon(Icons.dataset_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Muat Data Contoh'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                CheckedPopupMenuItem(
                  value: 'academic',
                  checked: controller.isAcademicMode,
                  child: const Text('Mode Akademik'),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        );

        if (isTablet) {
          return Scaffold(
            appBar: appBar,
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    backgroundColor: sp.sidebarBg,
                    selectedIndex: controller.activeTabIndex,
                    onDestinationSelected: controller.setActiveTab,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (var i = 0; i < _navItems.length; i++)
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible: compactBadgeCounts[i] > 0,
                            label: Text('${compactBadgeCounts[i]}'),
                            child: Icon(_navItems[i].outlinedIcon),
                          ),
                          selectedIcon: Icon(_navItems[i].icon),
                          label: Text(_navItems[i].shortTitle),
                        ),
                    ],
                  ),
                  VerticalDivider(width: 1, color: sp.cardBorder),
                  Expanded(child: animatedBody),
                ],
              ),
            ),
          );
        }

        // Mobile (< 640px)
        return Scaffold(
          appBar: appBar,
          body: SafeArea(child: animatedBody),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.activeTabIndex,
            onDestinationSelected: controller.setActiveTab,
            destinations: [
              for (var i = 0; i < _navItems.length; i++)
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: compactBadgeCounts[i] > 0,
                    label: Text('${compactBadgeCounts[i]}'),
                    child: Icon(_navItems[i].outlinedIcon),
                  ),
                  selectedIcon: Icon(_navItems[i].icon),
                  label: _navItems[i].shortTitle,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.controller,
    required this.badges,
    required this.onLoadSampleData,
    required this.onAcademicModeChanged,
  });

  final PantryController controller;
  final List<String> badges;
  final VoidCallback onLoadSampleData;
  final ValueChanged<bool> onAcademicModeChanged;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;
    final academic = controller.isAcademicMode;

    return Container(
      width: 245,
      decoration: BoxDecoration(
        color: sp.sidebarBg,
        border: Border(right: BorderSide(color: sp.cardBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.kitchen_rounded,
                    color: scheme.onPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Pantry',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Dapur & Paket Menu',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: sp.cardBorder, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                for (var i = 0; i < _navItems.length; i++)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: _SidebarNavTile(
                      title: _navItems[i].title,
                      subtitle: _navItems[i].subtitle,
                      mathTag: academic ? _navItems[i].mathTag : null,
                      icon: _navItems[i].icon,
                      badge: badges[i],
                      selected: controller.activeTabIndex == i,
                      onTap: () => controller.setActiveTab(i),
                    ),
                  ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: sp.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Baru mencoba?',
                          style: context.textTheme.titleSmall
                              ?.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Isi aplikasi dengan contoh stok, resep, dan menu kedai supaya langsung bisa dicoba.',
                          style: context.textTheme.bodySmall
                              ?.copyWith(fontSize: 11.5),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: onLoadSampleData,
                          icon: const Icon(Icons.dataset_rounded, size: 17),
                          label: const Text('Muat Data Contoh'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer: Sakelar kecil "Mode Akademik" (PRD v1.1 FR-5.2)
          Divider(color: sp.cardBorder, height: 1),
          InkWell(
            key: const ValueKey('academic-mode-toggle'),
            onTap: () => onAcademicModeChanged(!academic),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 17,
                    color: academic ? sp.mathFg : sp.mutedText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mode Akademik',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: academic ? sp.mathFg : scheme.onSurface,
                          ),
                        ),
                        Text(
                          academic ? 'Math Inspector aktif' : 'Untuk presentasi',
                          style: context.textTheme.bodySmall
                              ?.copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      key: const ValueKey('academic-mode-switch'),
                      value: academic,
                      onChanged: onAcademicModeChanged,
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

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badge,
    required this.selected,
    required this.onTap,
    this.mathTag,
  });

  final String title;
  final String subtitle;
  final String? mathTag;
  final IconData icon;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final sp = context.spColors;

    return Material(
      color: selected ? scheme.surface : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: selected ? sp.cardBorder : Colors.transparent,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? scheme.primary : sp.mutedText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11, color: sp.mutedText),
                    ),
                    if (mathTag != null)
                      Text(
                        mathTag!,
                        style: AppTheme.mathStyle(
                          context,
                          fontSize: 10.5,
                          color: selected ? sp.mathFg : sp.mutedText,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primaryContainer
                      : sp.subtleSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : sp.mutedText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTopToolbar extends StatelessWidget {
  const _DesktopTopToolbar({
    required this.controller,
    required this.onShowCreators,
  });

  final PantryController controller;
  final VoidCallback onShowCreators;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final academic = controller.isAcademicMode;

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: sp.cardBorder)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 760;
          return Row(
            children: [
              Icon(Icons.waving_hand_outlined, size: 18, color: sp.mutedText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kelola stok dapur, temukan resep, dan buat paket promo dengan mudah.',
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onShowCreators,
                icon: const Icon(Icons.groups_rounded, size: 17),
                label: const Text('PEMBUAT'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
              const SizedBox(width: 6),
              if (isCompact)
                IconButton(
                  onPressed: controller.toggleThemeMode,
                  tooltip: controller.themeMode == ThemeMode.dark
                      ? 'Mode Terang'
                      : 'Mode Gelap',
                  icon: Icon(
                    controller.themeMode == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    size: 20,
                  ),
                )
              else
                TextButton.icon(
                  onPressed: controller.toggleThemeMode,
                  icon: Icon(
                    controller.themeMode == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    size: 18,
                  ),
                  label: Text(
                    controller.themeMode == ThemeMode.dark
                        ? 'Mode Terang'
                        : 'Mode Gelap',
                  ),
                ),
              if (academic) ...[
                const SizedBox(width: 6),
                FilledButton.tonalIcon(
                  onPressed: controller.toggleDesktopInspector,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: Icon(
                    Icons.functions_rounded,
                    size: 18,
                    color: sp.mathFg,
                  ),
                  label: Text(
                    isCompact
                        ? (controller.isDesktopInspectorOpen
                            ? 'Tutup'
                            : 'Inspector')
                        : (controller.isDesktopInspectorOpen
                            ? 'Tutup Math Inspector'
                            : 'Buka Math Inspector'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
