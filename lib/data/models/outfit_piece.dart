//Yassa
class OutfitPiece {
  final String clothingItemId;
  final String role;

  const OutfitPiece({
    required this.clothingItemId,
    required this.role,
  });

  /// Pieces live in their own table, so the outfit id is passed in.
  Map<String, Object?> toMap(String outfitId) => {
        'outfit_id': outfitId,
        'clothing_item_id': clothingItemId,
        'role': role,
      };

  factory OutfitPiece.fromMap(Map<String, Object?> map) => OutfitPiece(
        clothingItemId: map['clothing_item_id'] as String,
        role: map['role'] as String,
      );
}
