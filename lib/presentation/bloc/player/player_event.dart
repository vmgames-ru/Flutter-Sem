part of 'player_bloc.dart';

abstract class PlayerEvent {}

class LoadPlayersEvent extends PlayerEvent {}

class AddPlayerEvent extends PlayerEvent {
  final String name;
  final int number;
  final String position;
  final String? imagePath;

  AddPlayerEvent({
    required this.name,
    required this.number,
    required this.position,
    this.imagePath,
  });
}

class UpdatePlayerEvent extends PlayerEvent {
  final String id;
  final String name;
  final int number;
  final String position;
  final String? imagePath;

  UpdatePlayerEvent({
    required this.id,
    required this.name,
    required this.number,
    required this.position,
    this.imagePath,
  });
}

class DeletePlayerEvent extends PlayerEvent {
  final String id;

  DeletePlayerEvent({required this.id});
}

class PickPlayerImageEvent extends PlayerEvent {}

class ClearCacheEvent extends PlayerEvent {}