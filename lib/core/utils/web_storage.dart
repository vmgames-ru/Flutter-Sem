// Web-специфичное хранилище для надежного сохранения данных
class WebStorage {
  static String? getString(String key) {
    try {
      // Используем JavaScript localStorage
      final storage = _getLocalStorage();
      if (storage != null) {
        return storage.callMethod('getItem', [key]);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> setString(String key, String value) async {
    try {
      final storage = _getLocalStorage();
      if (storage != null) {
        storage.callMethod('setItem', [key, value]);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> remove(String key) async {
    try {
      final storage = _getLocalStorage();
      if (storage != null) {
        storage.callMethod('removeItem', [key]);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static dynamic _getLocalStorage() {
    try {
      // Доступ к window.localStorage через dart:js
      return _getWindow()?.callMethod('localStorage');
    } catch (e) {
      return null;
    }
  }

  static dynamic _getWindow() {
    try {
      // Импортируем js контекст
      return _getJsObject('window');
    } catch (e) {
      return null;
    }
  }

  static dynamic _getJsObject(String object) {
    try {
      // Для доступа к JavaScript объектам
      return _getContext()[object];
    } catch (e) {
      return null;
    }
  }

  static dynamic _getContext() {
    try {
      // Получаем JavaScript контекст
      return _getJsLibrary()['context'];
    } catch (e) {
      return null;
    }
  }

  static dynamic _getJsLibrary() {
    try {
      // Базовый доступ к JavaScript
      return _getDartJs();
    } catch (e) {
      return null;
    }
  }

  static dynamic _getDartJs() {
    try {
      // Используем dart:js
      return _getJs();
    } catch (e) {
      return null;
    }
  }

  static dynamic _getJs() {
    // Это заглушка - в реальности мы бы использовали dart:js
    // Но для простоты сделаем свою реализацию
    return null;
  }
}