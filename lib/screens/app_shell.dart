import 'package:flutter/material.dart';

import '../core/math_engine.dart';
import '../state/pantry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/math_inspector_panel.dart';
import 'bundling_screen.dart';
import 'meal_planner_screen.dart';
import 'pantry_screen.dart';
import 'recipes_screen.dart';

/// App Shell Adaptif:
/// - Desktop/Proyektor (>= 1080px): Sidebar Kiri + Workspace Utama + Docked Math Inspector Kanan
/// - Tablet (640px - 1079px): NavigationRail + AppBar + Sheet Math Inspector
/// - Mobile (< 640px): AppBar + Bottom NavigationBar (4 item) + Sheet Math Inspector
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

  void _confirmLoadSampleData(BuildContext context) {
    controller.loadSampleData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Dataset contoh akademik berhasil dimuat ulang (Pantry, 10 Resep, Alergen, & Menu Kedai).',
        ),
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

    final readyCount = controller.recipes
        .where((r) {
          final e = controller.evaluateRecipe(r);
          return e.status == RecipeMatchStatus.ready && e.isAllergenSafe;
        })
        .length;
    final shoppingCount = controller.mealPlanShoppingMultiset.length;
    final bundleCount = controller.generatedBundlePackages.length;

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
                    readyCount: readyCount,
                    shoppingCount: shoppingCount,
                    bundleCount: bundleCount,
                    onLoadSampleData: () => _confirmLoadSampleData(context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        _DesktopTopToolbar(
                          controller: controller,
                          onLoadSampleData: () =>
                              _confirmLoadSampleData(context),
                        ),
                        Expanded(child: animatedBody),
                      ],
                    ),
                  ),
                  if (controller.isDesktopInspectorOpen)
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
                      'Set & Multiset Engine',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => _openMobileMathInspector(context),
              tooltip: 'Buka Math Inspector Akademik',
              icon: Icon(Icons.functions_rounded, color: sp.mathFg),
            ),
            IconButton(
              onPressed: () => _confirmLoadSampleData(context),
              tooltip: 'Muat Data Contoh (Load Sample Data)',
              icon: const Icon(Icons.dataset_rounded),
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
            const SizedBox(width: 6),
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
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: !controller.isPantryEmptySet,
                          label: Text('${controller.pantryUniqueCardinality}'),
                          child: const Icon(Icons.inventory_2_outlined),
                        ),
                        selectedIcon: const Icon(Icons.inventory_2_rounded),
                        label: const Text('Pantry'),
                      ),
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: readyCount > 0,
                          label: Text('$readyCount'),
                          child: const Icon(Icons.menu_book_outlined),
                        ),
                        selectedIcon: const Icon(Icons.menu_book_rounded),
                        label: const Text('Resep'),
                      ),
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: shoppingCount > 0,
                          label: Text('$shoppingCount'),
                          child: const Icon(Icons.shopping_cart_outlined),
                        ),
                        selectedIcon: const Icon(Icons.shopping_cart_rounded),
                        label: const Text('Belanja'),
                      ),
                      NavigationRailDestination(
                        icon: Badge(
                          isLabelVisible: bundleCount > 0,
                          label: Text('$bundleCount'),
                          child: const Icon(Icons.local_offer_outlined),
                        ),
                        selectedIcon: const Icon(Icons.local_offer_rounded),
                        label: const Text('Bundling'),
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
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: !controller.isPantryEmptySet,
                  label: Text('${controller.pantryUniqueCardinality}'),
                  child: const Icon(Icons.inventory_2_outlined),
                ),
                selectedIcon: const Icon(Icons.inventory_2_rounded),
                label: 'Pantry',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: readyCount > 0,
                  label: Text('$readyCount'),
                  child: const Icon(Icons.menu_book_outlined),
                ),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: 'Resep',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: shoppingCount > 0,
                  label: Text('$shoppingCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: const Icon(Icons.shopping_cart_rounded),
                label: 'Belanja',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: bundleCount > 0,
                  label: Text('$bundleCount'),
                  child: const Icon(Icons.local_offer_outlined),
                ),
                selectedIcon: const Icon(Icons.local_offer_rounded),
                label: 'Bundling',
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
    required this.readyCount,
    required this.shoppingCount,
    required this.bundleCount,
    required this.onLoadSampleData,
  });

  final PantryController controller;
  final int readyCount;
  final int shoppingCount;
  final int bundleCount;
  final VoidCallback onLoadSampleData;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;
    final scheme = context.colorScheme;

    final navItems = <({
      int index,
      String title,
      String mathTag,
      IconData icon,
      String badge
    })>[
      (
        index: 0,
        title: 'Inventaris Pantry',
        mathTag: 'Multiset S',
        icon: Icons.inventory_2_rounded,
        badge: controller.isPantryEmptySet
            ? '∅'
            : '${controller.pantryUniqueCardinality}',
      ),
      (
        index: 1,
        title: 'Resep & Alergen',
        mathTag: 'R ⊆ₘ S · R₁ ⊕ R₂',
        icon: Icons.menu_book_rounded,
        badge: '$readyCount siap',
      ),
      (
        index: 2,
        title: 'Meal Plan & Belanja',
        mathTag: '⋂ Rᵢ · T \\_m S',
        icon: Icons.shopping_cart_rounded,
        badge: '$shoppingCount beli',
      ),
      (
        index: 3,
        title: 'Paket Bundling',
        mathTag: 'Power Set P(M)',
        icon: Icons.local_offer_rounded,
        badge: '$bundleCount pkt',
      ),
    ];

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
                        'Set & Multiset Engine',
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
                for (final item in navItems)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: _SidebarNavTile(
                      title: item.title,
                      mathTag: item.mathTag,
                      icon: item.icon,
                      badge: item.badge,
                      selected: controller.activeTabIndex == item.index,
                      onTap: () => controller.setActiveTab(item.index),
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
                          'Demo & Presentasi UAS',
                          style: context.textTheme.titleSmall
                              ?.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Muat ulang data contoh lengkap untuk mendemokan seluruh alur < 5 menit.',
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
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.title,
    required this.mathTag,
    required this.icon,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String mathTag;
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
                      mathTag,
                      style: AppTheme.mathStyle(
                        context,
                        fontSize: 11,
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
    required this.onLoadSampleData,
  });

  final PantryController controller;
  final VoidCallback onLoadSampleData;

  @override
  Widget build(BuildContext context) {
    final sp = context.spColors;

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: sp.cardBorder)),
      ),
      child: Row(
        children: [
          Icon(Icons.school_outlined, size: 18, color: sp.mutedText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Matematika Diskrit — Implementasi Himpunan (Set) & Multiset',
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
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
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: controller.toggleDesktopInspector,
            icon: Icon(
              Icons.functions_rounded,
              size: 18,
              color: sp.mathFg,
            ),
            label: Text(
              controller.isDesktopInspectorOpen
                  ? 'Tutup Math Inspector'
                  : 'Buka Math Inspector',
            ),
          ),
        ],
      ),
    );
  }
}
