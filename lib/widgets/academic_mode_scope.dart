import 'package:flutter/widgets.dart';

/// Menyebarkan status "Mode Akademik" (PRD v1.1 Modul 5) ke seluruh widget,
/// termasuk dialog. Saat MATI (default), antarmuka utama wajib bebas dari
/// simbol/istilah matematika (Zero-Math UI Policy). Saat AKTIF, notasi
/// himpunan, panel "Lihat Logika Matematika", dan Math Inspector ditampilkan.
class AcademicModeScope extends InheritedWidget {
  const AcademicModeScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  /// Mengembalikan `true` jika Mode Akademik aktif. Default `false`.
  static bool of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AcademicModeScope>();
    return scope?.enabled ?? false;
  }

  @override
  bool updateShouldNotify(AcademicModeScope oldWidget) =>
      oldWidget.enabled != enabled;
}

/// Ekstensi ringkas: `context.isAcademicMode`.
extension AcademicModeContext on BuildContext {
  bool get isAcademicMode => AcademicModeScope.of(this);
}
