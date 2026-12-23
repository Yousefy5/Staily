//Yassa
import 'package:staily_app/data/models/outfit_piece.dart';

class Outfit {
  final String id;
  final String userId;
  final String name;
  final List<OutfitPiece> pieces;
  final String occasion;
  final String style;
  final String weather;
  bool isSaved;
  bool isFavorite;

  Outfit({
    required this.id,
    this.userId = '',
    required this.name,
    required this.pieces,
    required this.occasion,
    required this.style,
    required this.weather,
    this.isSaved = false,
    this.isFavorite = false,
  });

  /// [pieces] are not included: they are rows in the outfit pieces table.
  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'occasion': occasion,
        'style': style,
        'weather': weather,
        'is_saved': isSaved ? 1 : 0,
        'is_favorite': isFavorite ? 1 : 0,
      };

  factory Outfit.fromMap(
    Map<String, Object?> map, {
    List<OutfitPiece> pieces = const [],
  }) =>
      Outfit(
        id: map['id'] as String,
        userId: map['user_id'] as String? ?? '',
        name: map['name'] as String,
        pieces: pieces,
        occasion: map['occasion'] as String,
        style: map['style'] as String,
        weather: map['weather'] as String? ?? '',
        isSaved: map['is_saved'] == 1,
        isFavorite: map['is_favorite'] == 1,
      );
}
