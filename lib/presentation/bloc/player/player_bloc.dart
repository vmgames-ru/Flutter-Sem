import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/player_model.dart';
import '../../../domain/repositories/player_repository.dart';

part 'player_event.dart';
part 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final PlayerRepository playerRepository;
  final ImagePicker imagePicker = ImagePicker();

  PlayerBloc({required this.playerRepository}) : super(PlayerInitialState()) {
    on<LoadPlayersEvent>(_onLoadPlayers);
    on<AddPlayerEvent>(_onAddPlayer);
    on<UpdatePlayerEvent>(_onUpdatePlayer);
    on<DeletePlayerEvent>(_onDeletePlayer);
    on<PickPlayerImageEvent>(_onPickPlayerImage);
    on<ClearCacheEvent>(_onClearCache);
  }

  Future<void> _onLoadPlayers(
    LoadPlayersEvent event,
    Emitter<PlayerState> emit,
  ) async {
    print('🎯 BLOC: LoadPlayersEvent received');
    emit(PlayerLoadingState());
    try {
      final result = await playerRepository.getPlayers();
      result.fold(
        (error) {
          print('❌ BLOC: Error loading players: $error');
          emit(PlayerErrorState(message: error));
        },
        (players) {
          print('✅ BLOC: Players loaded successfully: ${players.length} players');
          emit(PlayersLoadedState(players: players));
        },
      );
    } catch (e) {
      print('❌ BLOC: Exception loading players: $e');
      emit(PlayerErrorState(message: 'Failed to load players: $e'));
    }
  }

  Future<void> _onAddPlayer(
    AddPlayerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    print('🎯 BLOC: AddPlayerEvent received');
    print('📊 BLOC: Player data - name: ${event.name}, number: ${event.number}, position: ${event.position}');
    
    try {
      final player = PlayerModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: event.name,
        number: event.number,
        position: event.position,
        imagePath: event.imagePath,
      );

      print('🎯 BLOC: Calling repository addPlayer');
      final result = await playerRepository.addPlayer(player);
      
      result.fold(
        (error) {
          print('❌ BLOC: Error adding player: $error');
          emit(PlayerErrorState(message: error));
        },
        (success) async {
          if (success) {
            print('✅ BLOC: Player added successfully, loading players...');
            
            // Добавим небольшую задержку чтобы данные успели сохраниться
            await Future.delayed(const Duration(milliseconds: 100));
            
            add(LoadPlayersEvent());
            emit(PlayerOperationSuccessState(message: 'Игрок успешно добавлен!'));
          } else {
            print('❌ BLOC: Failed to add player');
            emit(PlayerErrorState(message: 'Не удалось добавить игрока'));
          }
        },
      );
    } catch (e) {
      print('❌ BLOC: Exception adding player: $e');
      emit(PlayerErrorState(message: 'Ошибка при добавлении игрока: $e'));
    }
  }

  Future<void> _onUpdatePlayer(
    UpdatePlayerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final existingPlayer = await playerRepository.getPlayerById(event.id);
      
      existingPlayer.fold(
        (error) => emit(PlayerErrorState(message: error)),
        (player) async {
          if (player != null) {
            final updatedPlayer = player.copyWith(
              name: event.name,
              number: event.number,
              position: event.position,
              imagePath: event.imagePath,
            );

            final result = await playerRepository.updatePlayer(updatedPlayer);
            result.fold(
              (error) => emit(PlayerErrorState(message: error)),
              (success) {
                if (success) {
                  add(LoadPlayersEvent());
                  emit(PlayerOperationSuccessState(message: 'Игрок успешно обновлен!'));
                } else {
                  emit(PlayerErrorState(message: 'Не удалось обновить игрока'));
                }
              },
            );
          }
        },
      );
    } catch (e) {
      emit(PlayerErrorState(message: 'Ошибка при обновлении игрока: $e'));
    }
  }

  Future<void> _onDeletePlayer(
    DeletePlayerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final result = await playerRepository.deletePlayer(event.id);
      result.fold(
        (error) => emit(PlayerErrorState(message: error)),
        (success) {
          if (success) {
            add(LoadPlayersEvent());
            emit(PlayerOperationSuccessState(message: 'Игрок успешно удален!'));
          } else {
            emit(PlayerErrorState(message: 'Не удалось удалить игрока'));
          }
        },
      );
    } catch (e) {
      emit(PlayerErrorState(message: 'Ошибка при удалении игрока: $e'));
    }
  }

  Future<void> _onPickPlayerImage(
    PickPlayerImageEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final XFile? pickedFile = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        emit(PlayerImagePickedState(imagePath: pickedFile.path));
      }
    } catch (e) {
      emit(PlayerErrorState(message: 'Ошибка при выборе изображения: $e'));
    }
  }

  Future<void> _onClearCache(
    ClearCacheEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await playerRepository.clearLocalCache();
      add(LoadPlayersEvent());
    } catch (e) {
      emit(PlayerErrorState(message: 'Ошибка при очистке кэша: $e'));
    }
  }
}