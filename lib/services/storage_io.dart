import 'dart:io';

File _resolveStorageFile(String key) {
  final env = Platform.environment;
  final baseDir = env['LOCALAPPDATA'] ??
      env['APPDATA'] ??
      env['HOME'] ??
      Directory.systemTemp.path;
  final dir = Directory('$baseDir${Platform.pathSeparator}SmartPantryEngine');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  return File('${dir.path}${Platform.pathSeparator}$key.json');
}

Future<String?> readPersistedJson(String key) async {
  try {
    final file = _resolveStorageFile(key);
    if (await file.exists()) {
      return await file.readAsString();
    }
  } catch (_) {
    // Abaikan pada lingkungan read-only atau widget test
  }
  return null;
}

Future<void> writePersistedJson(String key, String value) async {
  try {
    final file = _resolveStorageFile(key);
    await file.writeAsString(value, flush: true);
  } catch (_) {
    // Abaikan pada lingkungan read-only atau widget test
  }
}
