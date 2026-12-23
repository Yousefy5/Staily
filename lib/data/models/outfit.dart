//Yassa
import 'package:staily_app/data/models/outfit_piece.dart';
class Outfit {
  final String id;
  final String name;
  final List<OutfitPiece> pieces;
  final String occasion;
  final String style;
  final String weather;
  bool isSaved;
  bool isFavorite;

  Outfit({
    required this.id,
    required this.name,
    required this.pieces,
    required this.occasion,
    required this.style,
    required this.weather,
    this.isSaved = false,
    this.isFavorite = false,
  });
}
