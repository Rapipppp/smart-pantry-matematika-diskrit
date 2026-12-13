import 'storage_stub.dart'
    if (dart.library.io) 'storage_io.dart'
    if (dart.library.js_interop) 'storage_web.dart' as impl;

/// Layanan persistensi lokal otomatis lintas platform:
/// - Web: menggunakan `window.localStorage` (PRD §6 & §7.3)
/// - Desktop / Mobile: menggunakan file JSON lokal di direktori aplikasi pengguna
class StorageService {
  StorageService._();

  static const String stateStorageKey = 'smart_pantry_state_v1';

  static Future<String?> loadStateJson() => impl.readPersistedJson(stateStorageKey);

  static Future<void> saveStateJson(String jsonString) =>
      impl.writePersistedJson(stateStorageKey, jsonString);
}
