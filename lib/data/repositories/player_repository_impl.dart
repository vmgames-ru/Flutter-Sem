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
      print('🔄 GET PLAYERS CALLED');
      
      // Простая реализация - используем SharedPreferences
      final players = await _getPlayersFromLocal();
      print('📥 LOADED ${players.length} PLAYERS');
      
      return Right(players);
    } catch (e) {
      print('❌ ERROR LOADING PLAYERS: $e');
      return const Left('Не удалось загрузить игроков');
    }
  }

  @override
  Future<Either<String, PlayerModel?>> getPlayerById(String id) async {
    try {
      final players = await _getPlayersFromLocal();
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
      print('➕ ADDING PLAYER: ${player.name}');
      print('📊 PLAYER DATA: id=${player.id}, name=${player.name}, number=${player.number}, position=${player.position}');
      
      // Получаем текущих игроков
      final currentPlayers = await _getPlayersFromLocal();
      print('📋 CURRENT PLAYERS COUNT: ${currentPlayers.length}');
      
      // Добавляем нового игрока
      currentPlayers.add(player);
      print('📈 AFTER ADDING: ${currentPlayers.length} PLAYERS');
      
      // Сохраняем
      final saveResult = await _savePlayersToLocal(currentPlayers);
      print('💾 SAVE RESULT: $saveResult');
      
      if (saveResult) {
        print('✅ PLAYER SUCCESSFULLY SAVED');
        return const Right(true);
      } else {
        print('❌ FAILED TO SAVE PLAYER');
        return const Left('Ошибка при сохранении игрока');
      }
    } catch (e) {
      print('❌ ERROR ADDING PLAYER: $e');
      print('🎯 ERROR TYPE: ${e.runtimeType}');
      return Left('Ошибка при добавлении игрока: $e');
    }
  }

  @override
  Future<Either<String, bool>> updatePlayer(PlayerModel player) async {
    try {
      final currentPlayers = await _getPlayersFromLocal();
      final index = currentPlayers.indexWhere((p) => p.id == player.id);
      if (index != -1) {
        currentPlayers[index] = player;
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
      final currentPlayers = await _getPlayersFromLocal();
      currentPlayers.removeWhere((player) => player.id == id);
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

  // SharedPreferences хранилище
  Future<bool> _savePlayersToLocal(List<PlayerModel> players) async {
    try {
      final playersJson = players.map((player) => player.toJson()).toList();
      final jsonString = json.encode(playersJson);
      print('💾 SAVING TO SHAREDPREFERENCES: ${players.length} PLAYERS');
      print('📝 JSON DATA: $jsonString');
      
      final result = await _prefs.setString('players', jsonString);
      print('💾 SAVE OPERATION RESULT: $result');
      
      // Немедленно проверим сохранение
      final verify = _prefs.getString('players');
      print('🔍 IMMEDIATE VERIFICATION: ${verify != null ? "DATA EXISTS" : "NULL"}');
      
      return result;
    } catch (e) {
      print('❌ ERROR SAVING TO SHAREDPREFERENCES: $e');
      return false;
    }
  }

  Future<List<PlayerModel>> _getPlayersFromLocal() async {
    try {
      final playersJson = _prefs.getString('players');
      print('📖 READING FROM SHAREDPREFERENCES: ${playersJson != null ? "DATA EXISTS" : "NULL"}');
      
      if (playersJson != null && playersJson.isNotEmpty) {
        final list = json.decode(playersJson) as List;
        final players = list.map((item) => PlayerModel.fromJson(item)).toList();
        print('📥 SUCCESSFULLY LOADED ${players.length} PLAYERS');
        return players;
      }
      print('📭 SHAREDPREFERENCES IS EMPTY');
      return [];
    } catch (e) {
      print('❌ ERROR READING FROM SHAREDPREFERENCES: $e');
      return [];
    }
  }

  @override
  Future<Either<String, bool>> clearLocalCache() async {
    try {
      print('🗑️ CLEARING CACHE');
      await _prefs.remove('players');
      print('✅ CACHE CLEARED');
      return const Right(true);
    } catch (e) {
      print('❌ ERROR CLEARING CACHE: $e');
      return Left('Ошибка при очистке кэша: $e');
    }
  }
}