import 'dart:convert';
import 'local_storage.dart';

// Универсальный хелпер для работы с разными типами хранилищ
class StorageHelper {
  static const String _playersKey = 'football_players_data';
  
  // Основной метод получения игроков (приоритет: localStorage → SharedPreferences → Hive)
  static List<Map<String, dynamic>> getPlayers() {
    try {
      // 1. Пробуем localStorage (самый надежный для Web)
      final localStorageData = _getFromLocalStorage();
      if (localStorageData.isNotEmpty) {
        print('✅ Loaded from localStorage: ${localStorageData.length} players');
        return localStorageData;
      }
      
      return [];
    } catch (e) {
      print('❌ StorageHelper getPlayers error: $e');
      return [];
    }
  }
  
  // Основной метод сохранения игроков
  static Future<bool> savePlayers(List<Map<String, dynamic>> players) async {
    try {
      // Сохраняем во все доступные хранилища
      final results = await Future.wait([
        _saveToLocalStorage(players),
      ]);
      
      // Возвращаем true если хотя бы одно сохранение удалось
      return results.any((result) => result);
    } catch (e) {
      print('❌ StorageHelper savePlayers error: $e');
      return false;
    }
  }
  
  // Очистка всех данных
  static Future<bool> clearAll() async {
    try {
      await LocalStorage.remove(_playersKey);
      print('✅ All storage cleared');
      return true;
    } catch (e) {
      print('❌ StorageHelper clearAll error: $e');
      return false;
    }
  }
  
  // Проверка доступности хранилищ
  static Future<Map<String, bool>> checkStorageAvailability() async {
    return {
      'localStorage': LocalStorage.isAvailable(),
    };
  }

  // ========== PRIVATE METHODS ==========
  
  static List<Map<String, dynamic>> _getFromLocalStorage() {
    try {
      final data = LocalStorage.getString(_playersKey);
      if (data != null && data.isNotEmpty) {
        final list = json.decode(data) as List;
        return list.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
  
  static Future<bool> _saveToLocalStorage(List<Map<String, dynamic>> players) async {
    try {
      final jsonString = json.encode(players);
      return await LocalStorage.setString(_playersKey, jsonString);
    } catch (e) {
      return false;
    }
  }
}