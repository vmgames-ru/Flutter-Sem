part of 'player_bloc.dart';

abstract class PlayerState {}

class PlayerInitialState extends PlayerState {}

class PlayerLoadingState extends PlayerState {}

class PlayersLoadedState extends PlayerState {
  final List<PlayerModel> players;

  PlayersLoadedState({required this.players});
}

class PlayerErrorState extends PlayerState {
  final String message;

  PlayerErrorState({required this.message});
}

class PlayerImagePickedState extends PlayerState {
  final String imagePath;

  PlayerImagePickedState({required this.imagePath});
}

class PlayerOperationSuccessState extends PlayerState {
  final String message;

  PlayerOperationSuccessState({required this.message});
}