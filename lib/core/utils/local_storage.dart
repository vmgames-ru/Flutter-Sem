import 'dart:convert';
import 'package:js/js.dart';

// JavaScript интерфейс для localStorage
@JS('localStorage.getItem')
external String? jsGetItem(String key);

@JS('localStorage.setItem')
external void jsSetItem(String key, String value);

@JS('localStorage.removeItem')
external void jsRemoveItem(String key);

// Класс для работы с localStorage
class LocalStorage {
  static String? getString(String key) {
    try {
      final result = jsGetItem(key);
      return result;
    } catch (e) {
      print('❌ LocalStorage get error: $e');
      return null;
    }
  }

  static Future<bool> setString(String key, String value) async {
    try {
      jsSetItem(key, value);
      return true;
    } catch (e) {
      print('❌ LocalStorage set error: $e');
      return false;
    }
  }

  static Future<bool> remove(String key) async {
    try {
      jsRemoveItem(key);
      return true;
    } catch (e) {
      print('❌ LocalStorage remove error: $e');
      return false;
    }
  }

  // Проверка доступности localStorage
  static bool isAvailable() {
    try {
      // Пробуем прочитать/записать тестовое значение
      final testKey = '__test__';
      final testValue = 'test';
      jsSetItem(testKey, testValue);
      final result = jsGetItem(testKey);
      jsRemoveItem(testKey);
      return result == testValue;
    } catch (e) {
      return false;
    }
  }
}