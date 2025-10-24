class PlayerEntity {
  final String id;
  final String name;
  final int number;
  final String position;
  final String? imagePath;
  final String? imageUrl;

  PlayerEntity({
    required this.id,
    required this.name,
    required this.number,
    required this.position,
    this.imagePath,
    this.imageUrl,
  });

  @override
  String toString() {
    return 'PlayerEntity(id: $id, name: $name, number: $number, position: $position)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is PlayerEntity &&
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