import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/player/player_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль команды'),
        backgroundColor: Colors.purple[700],
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<PlayerBloc, PlayerState>(
        builder: (context, state) {
          int totalPlayers = 0;
          Map<String, int> positionStats = {};
          
          if (state is PlayersLoadedState) {
            totalPlayers = state.players.length;
            
            // Считаем статистику по амплуа
            for (var player in state.players) {
              positionStats[player.position] = 
                  (positionStats[player.position] ?? 0) + 1;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Карточка информации о команде
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.purple,
                          child: Icon(
                            Icons.sports_soccer,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Футбольная команда',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Игроков в команде: $totalPlayers',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Статистика по амплуа
                const Text(
                  'Статистика по амплуа:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                if (positionStats.isNotEmpty)
                  ...positionStats.entries.map((entry) => 
                    _buildPositionStatCard(entry.key, entry.value, totalPlayers)
                  )
                else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Нет данных о игроках'),
                    ),
                  ),
                
                const SizedBox(height: 20),
                
                // Настройки приложения
                const Text(
                  'Настройки приложения:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.cloud_sync, color: Colors.blue),
                        title: const Text('Синхронизация с Firebase'),
                        subtitle: const Text('Облачное хранилище данных'),
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {
                            // TODO: Реализовать переключение Firebase
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.storage, color: Colors.green),
                        title: const Text('Локальное хранилище'),
                        subtitle: const Text('Данные на устройстве'),
                        trailing: Switch(
                          value: true,
                          onChanged: (value) {
                            // TODO: Реализовать переключение локального хранилища
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications, color: Colors.orange),
                        title: const Text('Уведомления'),
                        subtitle: const Text('Оповещения о изменениях'),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {
                            // TODO: Реализовать уведомления
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Действия
                const Text(
                  'Действия:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.refresh, color: Colors.blue),
                      label: const Text('Обновить данные'),
                      onPressed: () {
                        context.read<PlayerBloc>().add(LoadPlayersEvent());
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Данные обновлены'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Очистить кэш'),
                      onPressed: () {
                        _showClearCacheDialog(context);
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.help, color: Colors.green),
                      label: const Text('Справка'),
                      onPressed: () {
                        _showHelpDialog(context);
                      },
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // Информация о приложении
                Card(
                  color: Colors.grey[100],
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'О приложении',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Football Team Manager'),
                        Text('Версия 1.0.0'),
                        Text('Управление футбольной командой'),
                        SizedBox(height: 8),
                        Text(
                          'Технологии: Flutter, BLoC, Firebase, SharedPreferences',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPositionStatCard(String position, int count, int total) {
    double percentage = total > 0 ? (count / total * 100) : 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _getPositionIcon(position),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    position,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('$count игроков (${percentage.toStringAsFixed(1)}%)'),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _getPositionColor(position),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Icon _getPositionIcon(String position) {
    switch (position) {
      case 'Вратарь':
        return const Icon(Icons.sports, color: Colors.red);
      case 'Защитник':
        return const Icon(Icons.shield, color: Colors.blue);
      case 'Полузащитник':
        return const Icon(Icons.run_circle, color: Colors.green);
      case 'Нападающий':
        return const Icon(Icons.flag, color: Colors.orange);
      default:
        return const Icon(Icons.person, color: Colors.grey);
    }
  }

  Color _getPositionColor(String position) {
    switch (position) {
      case 'Вратарь':
        return Colors.red;
      case 'Защитник':
        return Colors.blue;
      case 'Полузащитник':
        return Colors.green;
      case 'Нападающий':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить кэш'),
        content: const Text('Вы уверены, что хотите очистить локальный кэш? Все данные будут удалены.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              // Вызываем метод очистки кэша через BLoC
              context.read<PlayerBloc>().add(ClearCacheEvent());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Кэш очищен'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Очистить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Справка'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Football Team Manager',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 12),
              Text('• Добавляйте игроков с фото и информацией'),
              Text('• Просматривайте статистику команды'),
              Text('• Данные сохраняются локально и в облаке'),
              SizedBox(height: 12),
              Text(
                'Технологии:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('• Flutter с архитектурой BLoC'),
              Text('• Firebase для облачного хранения'),
              Text('• SharedPreferences для локальных данных'),
              Text('• Image Picker для работы с фото'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }
}