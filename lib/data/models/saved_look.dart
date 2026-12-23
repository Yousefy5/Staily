/// An outfit that a user saved, and when.
class SavedLook {
  final String id;
  final String userId;
  final String outfitId;
  final DateTime savedAt;

  const SavedLook({
    required this.id,
    required this.userId,
    required this.outfitId,
    required this.savedAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'outfit_id': outfitId,
        'saved_at': savedAt.toIso8601String(),
      };

  factory SavedLook.fromMap(Map<String, Object?> map) => SavedLook(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        outfitId: map['outfit_id'] as String,
        savedAt: DateTime.parse(map['saved_at'] as String),
      );
}
