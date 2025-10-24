import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_model.dart';
import '../../domain/repositories/player_repository.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  final FirebaseFirestore? _firestore;
  final SharedPreferences _prefs;
  final Box _playersBox;

  PlayerRepositoryImpl({
    required FirebaseFirestore? firestore,
    required SharedPreferences prefs,
  })  : _firestore = firestore,
        _prefs = prefs,
        _playersBox = Hive.box('playersBox');

  @override
  Future<Either<String, List<PlayerModel>>> getPlayers() async {
    try {
      // Пробуем получить из Hive
      final hivePlayers = _getPlayersFromHive();
      if (hivePlayers.isNotEmpty) {
        return Right(hivePlayers);
      }
      
      // Если Hive пуст, пробуем SharedPreferences (для обратной совместимости)
      final localPlayers = await _getPlayersFromLocal();
      if (localPlayers.isNotEmpty) {
        // Мигрируем данные из SharedPreferences в Hive
        await _savePlayersToHive(localPlayers);
        return Right(localPlayers);
      }
      
      return const Right([]);
    } catch (e) {
      return const Left('Не удалось загрузить игроков');
    }
  }

  @override
  Future<Either<String, PlayerModel?>> getPlayerById(String id) async {
    try {
      final players = _getPlayersFromHive();
      final player = players.firstWhere(
        (p) => p.id == id,
        orElse: () => PlayerModel(id: '', name: '', number: 0, position: ''),
      );
      
      if (player.id.isNotEmpty) {
        return Right(player);
      }
      
      return const Right(null);
    } catch (e) {
      return Left('Ошибка при получении игрока: $e');
    }
  }

  @override
  Future<Either<String, bool>> addPlayer(PlayerModel player) async {
    try {
      final currentPlayers = _getPlayersFromHive();
      currentPlayers.add(player);
      await _savePlayersToHive(currentPlayers);
      
      // Также сохраняем в SharedPreferences для обратной совместимости
      await _savePlayersToLocal(currentPlayers);
      
      return const Right(true);
    } catch (e) {
      return Left('Ошибка при добавлении игрока: $e');
    }
  }

  @override
  Future<Either<String, bool>> updatePlayer(PlayerModel player) async {
    try {
      final currentPlayers = _getPlayersFromHive();
      final index = currentPlayers.indexWhere((p) => p.id == player.id);
      if (index != -1) {
        currentPlayers[index] = player;
        await _savePlayersToHive(currentPlayers);
        await _savePlayersToLocal(currentPlayers);
      }
      
      return const Right(true);
    } catch (e) {
      return Left('Ошибка при обновлении игрока: $e');
    }
  }

  @override
  Future<Either<String, bool>> deletePlayer(String id) async {
    try {
      final currentPlayers = _getPlayersFromHive();
      currentPlayers.removeWhere((player) => player.id == id);
      await _savePlayersToHive(currentPlayers);
      await _savePlayersToLocal(currentPlayers);
      
      return const Right(true);
    } catch (e) {
      return Left('Ошибка при удалении игрока: $e');
    }
  }

  @override
  Future<Either<String, String>> savePlayerImage(String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(imagePath);
  }

  // Hive хранилище
  List<PlayerModel> _getPlayersFromHive() {
    try {
      final playersJson = _playersBox.get('players');
      if (playersJson != null && playersJson.isNotEmpty) {
        final list = json.decode(playersJson) as List;
        return list.map((item) => PlayerModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> _savePlayersToHive(List<PlayerModel> players) async {
    try {
      final playersJson = players.map((player) => player.toJson()).toList();
      final jsonString = json.encode(playersJson);
      await _playersBox.put('players', jsonString);
    } catch (e) {
      // Игнорируем ошибку
    }
  }

  // SharedPreferences (для обратной совместимости)
  Future<bool> _savePlayersToLocal(List<PlayerModel> players) async {
    try {
      final playersJson = players.map((player) => player.toJson()).toList();
      final jsonString = json.encode(playersJson);
      return await _prefs.setString('players', jsonString);
    } catch (e) {
      return false;
    }
  }

  Future<List<PlayerModel>> _getPlayersFromLocal() async {
    try {
      final playersJson = _prefs.getString('players');
      if (playersJson != null && playersJson.isNotEmpty) {
        final list = json.decode(playersJson) as List;
        return list.map((item) => PlayerModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Either<String, bool>> clearLocalCache() async {
    try {
      await _playersBox.delete('players');
      await _prefs.remove('players');
      return const Right(true);
    } catch (e) {
      return Left('Ошибка при очистке кэша: $e');
    }
  }
}