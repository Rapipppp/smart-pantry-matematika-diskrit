import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'state/pantry_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/academic_mode_scope.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = PantryController();
  await controller.initialize();
  runApp(SmartPantryApp(controller: controller));
}

class SmartPantryApp extends StatefulWidget {
  const SmartPantryApp({
    super.key,
    this.controller,
  });

  final PantryController? controller;

  @override
  State<SmartPantryApp> createState() => _SmartPantryAppState();
}

class _SmartPantryAppState extends State<SmartPantryApp> {
  late final PantryController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = PantryController(enablePersistence: false)
        ..loadSampleData(silent: true);
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Smart Pantry & Generator Paket Menu',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          builder: (context, child) => AcademicModeScope(
            enabled: _controller.isAcademicMode,
            child: child ?? const SizedBox.shrink(),
          ),
          home: SmartPantryAppShell(controller: _controller),
        );
      },
    );
  }
}
