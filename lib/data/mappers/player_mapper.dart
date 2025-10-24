import '../models/player_model.dart';
import '../../domain/entities/player_entity.dart';

class PlayerMapper {
  static PlayerEntity modelToEntity(PlayerModel model) {
    return PlayerEntity(
      id: model.id,
      name: model.name,
      number: model.number,
      position: model.position,
      imagePath: model.imagePath,
      imageUrl: model.imageUrl,
    );
  }

  static PlayerModel entityToModel(PlayerEntity entity) {
    return PlayerModel(
      id: entity.id,
      name: entity.name,
      number: entity.number,
      position: entity.position,
      imagePath: entity.imagePath,
      imageUrl: entity.imageUrl,
    );
  }

  static List<PlayerEntity> modelsToEntities(List<PlayerModel> models) {
    return models.map((model) => modelToEntity(model)).toList();
  }

  static List<PlayerModel> entitiesToModels(List<PlayerEntity> entities) {
    return entities.map((entity) => entityToModel(entity)).toList();
  }
}