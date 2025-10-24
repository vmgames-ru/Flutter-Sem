import 'package:json_annotation/json_annotation.dart';

part 'player_model.g.dart';

@JsonSerializable()
class PlayerModel {
  final String id;
  final String name;
  final int number;
  final String position;
  final String? imagePath;
  final String? imageUrl;

  PlayerModel({
    required this.id,
    required this.name,
    required this.number,
    required this.position,
    this.imagePath,
    this.imageUrl,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerModelToJson(this);

  PlayerModel copyWith({
    String? id,
    String? name,
    int? number,
    String? position,
    String? imagePath,
    String? imageUrl,
  }) {
    return PlayerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      number: number ?? this.number,
      position: position ?? this.position,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() {
    return 'PlayerModel(id: $id, name: $name, number: $number, position: $position)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is PlayerModel &&
        other.id == id &&
        other.name == name &&
        other.number == number &&
        other.position == position &&
        other.imagePath == imagePath &&
        other.imageUrl == imageUrl;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        number.hashCode ^
        position.hashCode ^
        imagePath.hashCode ^
        imageUrl.hashCode;
  }
}