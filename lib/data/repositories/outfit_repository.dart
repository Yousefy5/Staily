import 'package:sqflite/sqflite.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/outfit_piece.dart';

/// An outfit is stored in two tables, so every write is a transaction:
/// either both tables change or neither does.
class OutfitRepository {
  final Database _db;

  OutfitRepository(this._db);

  Future<void> add(Outfit outfit) => _db.transaction((txn) async {
        await txn.insert('outfits', outfit.toMap());
        await _insertPieces(txn, outfit);
      });

  Future<Outfit?> getById(String id) async {
    final found = await _load('id = ?', [id]);
    return found.isEmpty ? null : found.first;
  }

  Future<List<Outfit>> getAll(String userId) => _load('user_id = ?', [userId]);

  Future<void> update(Outfit outfit) => _db.transaction((txn) async {
        await txn.update('outfits', outfit.toMap(),
            where: 'id = ?', whereArgs: [outfit.id]);
        await _deletePieces(txn, outfit.id);
        await _insertPieces(txn, outfit);
      });

  Future<void> delete(String id) => _db.transaction((txn) async {
        await _deletePieces(txn, id);
        await txn.delete('outfits', where: 'id = ?', whereArgs: [id]);
      });

  Future<List<Outfit>> _load(String where, List<Object?> args) async {
    final rows = await _db.query('outfits', where: where, whereArgs: args);
    final outfits = <Outfit>[];
    for (final row in rows) {
      final pieces = await _db.query('outfit_pieces',
          where: 'outfit_id = ?', whereArgs: [row['id']]);
      outfits.add(Outfit.fromMap(row,
          pieces: pieces.map(OutfitPiece.fromMap).toList()));
    }
    return outfits;
  }

  Future<void> _insertPieces(Transaction txn, Outfit outfit) async {
    for (final piece in outfit.pieces) {
      await txn.insert('outfit_pieces', piece.toMap(outfit.id));
    }
  }

  Future<void> _deletePieces(Transaction txn, String outfitId) async {
    await txn.delete('outfit_pieces',
        where: 'outfit_id = ?', whereArgs: [outfitId]);
  }
}
