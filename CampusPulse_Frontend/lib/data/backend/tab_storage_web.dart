import 'package:web/web.dart' as web;

/// Session storage can be blocked by the browser; the app then works as
/// before, only without coming back to the same screen after a reload.
String? read(String key) {
  try {
    return web.window.sessionStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

void write(String key, String? value) {
  try {
    if (value == null) {
      web.window.sessionStorage.removeItem(key);
    } else {
      web.window.sessionStorage.setItem(key, value);
    }
  } catch (_) {
    // Blocked: nothing to keep.
  }
}
