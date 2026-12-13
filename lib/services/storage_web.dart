import 'package:web/web.dart' as web;

Future<String?> readPersistedJson(String key) async {
  try {
    return web.window.localStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

Future<void> writePersistedJson(String key, String value) async {
  try {
    web.window.localStorage.setItem(key, value);
  } catch (_) {
    // Abaikan jika browser memblokir storage
  }
}
