import 'package:parts_work/data/database.dart';
import 'package:parts_work/data/models.dart';
import 'package:sqflite/sqflite.dart';

class ConversationRepository {
  ConversationRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<ConversationSummary>> listConversations() async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT c.id AS id,
             c.title AS title,
             c.updated_at AS updated_at,
             (
               SELECT m.body
               FROM messages m
               WHERE m.conversation_id = c.id
               ORDER BY m.created_at DESC, m.id DESC
               LIMIT 1
             ) AS preview
      FROM conversations c
      ORDER BY c.updated_at DESC, c.id DESC
    ''');
    return rows
        .map(
          (row) => ConversationSummary(
            id: row['id'] as int,
            title: row['title'] as String,
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row['updated_at'] as int,
            ),
            preview: row['preview'] as String?,
          ),
        )
        .toList();
  }

  Future<ConversationDetails?> getConversation(int id) async {
    final db = await _database.database;
    final conversations = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (conversations.isEmpty) {
      return null;
    }
    final parts = await _partsFor(db, id);
    final messages = await db.rawQuery(
      '''
      SELECT m.id AS id,
             m.body AS body,
             m.created_at AS created_at,
             m.part_id AS part_id,
             p.name AS part_name,
             p.color_index AS color_index,
             p.tail_direction AS tail_direction
      FROM messages m
      INNER JOIN parts p ON p.id = m.part_id
      WHERE m.conversation_id = ?
      ORDER BY m.created_at ASC, m.id ASC
      ''',
      [id],
    );
    return ConversationDetails(
      id: id,
      title: conversations.first['title'] as String,
      parts: parts,
      messages: messages
          .map(
            (row) => ChatMessage(
              id: row['id'] as int,
              partId: row['part_id'] as int,
              partName: row['part_name'] as String,
              colorIndex: row['color_index'] as int,
              tailDirection: row['tail_direction'] as int,
              body: row['body'] as String,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                row['created_at'] as int,
              ),
            ),
          )
          .toList(),
    );
  }

  Future<int> createConversation({
    required String title,
    required List<String> partNames,
  }) async {
    if (partNames.length < 2 || partNames.length > 5) {
      throw ArgumentError('A conversation needs between 2 and 5 parts.');
    }
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.transaction((txn) async {
      final id = await txn.insert('conversations', {
        'title': title.trim().isEmpty ? 'Untitled conversation' : title.trim(),
        'created_at': now,
        'updated_at': now,
      });
      for (var index = 0; index < partNames.length; index++) {
        final raw = partNames[index].trim();
        await txn.insert('parts', {
          'conversation_id': id,
          'name': raw.isEmpty ? 'Part ${index + 1}' : raw,
          'color_index': index,
          'tail_direction': index % TailDirection.values.length,
          'sort_order': index,
        });
      }
      return id;
    });
  }

  Future<void> addMessage({
    required int conversationId,
    required int partId,
    required String body,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      await txn.insert('messages', {
        'conversation_id': conversationId,
        'part_id': partId,
        'body': trimmed,
        'created_at': now,
      });
      await txn.update(
        'conversations',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [conversationId],
      );
    });
  }

  Future<void> renameConversation({
    required int id,
    required String title,
    required String fallback,
  }) async {
    final cleaned = title.trim().isEmpty ? fallback : title.trim();
    final db = await _database.database;
    await db.update(
      'conversations',
      {
        'title': cleaned,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> renameParts({
    required int conversationId,
    required Map<int, String> names,
  }) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final parts = await _partsFor(txn, conversationId);
      for (final part in parts) {
        final requested = names[part.id];
        if (requested == null) {
          continue;
        }
        final cleaned = requested.trim().isEmpty
            ? 'Part ${part.sortOrder + 1}'
            : requested.trim();
        if (cleaned == part.name) {
          continue;
        }
        await txn.update(
          'parts',
          {'name': cleaned},
          where: 'id = ?',
          whereArgs: [part.id],
        );
      }
      await txn.update(
        'conversations',
        {'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [conversationId],
      );
    });
  }

  Future<void> deleteConversation(int id) async {
    final db = await _database.database;
    await db.delete('conversations', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Part>> _partsFor(DatabaseExecutor db, int conversationId) async {
    final rows = await db.query(
      'parts',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'sort_order ASC',
    );
    return rows
        .map(
          (row) => Part(
            id: row['id'] as int,
            conversationId: row['conversation_id'] as int,
            name: row['name'] as String,
            colorIndex: row['color_index'] as int,
            tailDirection: row['tail_direction'] as int,
            sortOrder: row['sort_order'] as int,
          ),
        )
        .toList();
  }
}
