import 'package:dartz/dartz.dart';
import '../../data/models/player_model.dart';

abstract class PlayerRepository {
  // Получить всех игроков
  Future<Either<String, List<PlayerModel>>> getPlayers();
  
  // Получить игрока по ID
  Future<Either<String, PlayerModel?>> getPlayerById(String id);
  
  // Добавить нового игрока
  Future<Either<String, bool>> addPlayer(PlayerModel player);
  
  // Обновить существующего игрока
  Future<Either<String, bool>> updatePlayer(PlayerModel player);
  
  // Удалить игрока
  Future<Either<String, bool>> deletePlayer(String id);
  
  // Сохранить изображение игрока
  Future<Either<String, String>> savePlayerImage(String imagePath);
  
  // Очистить локальный кэш
  Future<Either<String, bool>> clearLocalCache();
}