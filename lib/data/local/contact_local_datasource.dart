import 'package:contact_manager/data/models/sync_queue_item.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:contact_manager/domain/entity/contact.dart';
import 'package:uuid/uuid.dart';

import '../models/contact_model.dart';

class ContactLocalDatasource {
  Future<Database>? _db;
  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'contacts.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE contacts(
        local_id TEXT PRIMARY KEY,
        server_id INTEGER UNIQUE,
        name TEXT NOT NULL,
        email TEXT,
        phone_no TEXT,
        avatar_url TEXT,
        sync_status TEXT NOT NULL
        )
        ''');
        await db.execute('''
      CREATE TABLE sync_queue(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      local_id TEXT NOT NULL,
      server_id INTEGER,
      op TEXT NOT NULL,
      retry_count INTEGER NOT NULL DEFAULT 0,
      next_retry_at INTEGER NOT NULL DEFAULT 0
       )
      ''');
      },
    );
  }

  Future<List<ContactModel>> getContacts() async {
    final db = await database;
    final contactMaps = await db.query(
      'contacts',
      orderBy: 'CASE WHEN server_id IS NULL THEN 0 ELSE 1 END, rowid',
    );
    return contactMaps.map((map) => ContactModel.fromMap(map)).toList();
  }

  Future<void> insertContact(ContactModel c) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('contacts', c.toMap());
      await txn.insert('sync_queue', {'local_id': c.localId, 'op': 'create'});
    });
  }

  Future<void> updateContact(ContactModel c) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'contacts',
        c.toMap(),
        where: 'local_id = ?',
        whereArgs: [c.localId],
      );
      final queued = await txn.query(
        'sync_queue',
        where: 'local_id = ?',
        whereArgs: [c.localId],
      );
      if (queued.isEmpty) {
        await txn.insert('sync_queue', {
          'local_id': c.localId,
          'server_id': c.serverId,
          'op': 'update',
        });
      } else {
        // already queued (create or update): keep it, reset its retries
        await txn.update(
          'sync_queue',
          {'retry_count': 0, 'next_retry_at': 0},
          where: 'local_id = ?',
          whereArgs: [c.localId],
        );
      }
    });
  }

  Future<void> deleteContact(String localId) async {
    final db = await database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'contacts',
        where: 'local_id = ?',
        whereArgs: [localId],
      );
      if (rows.isEmpty) return;
      final contact = ContactModel.fromMap(rows.first);

      await txn.delete('contacts', where: 'local_id = ?', whereArgs: [localId]);
      await txn.delete(
        'sync_queue',
        where: 'local_id = ?',
        whereArgs: [localId],
      );

      if (contact.serverId != null) {
        // it exists on the server, so the delete must be synced
        await txn.insert('sync_queue', {
          'local_id': localId,
          'server_id': contact.serverId,
          'op': 'delete',
        });
      }
      // serverId == null: never reached the server, nothing to sync
    });
  }

  Future<void> upsertFromRemote(List<ContactModel> contacts) async {
    if (contacts.isEmpty) return;
    final db = await database;

    await db.transaction((txn) async {
      final pendingDeletes = (await txn.query(
        'sync_queue',
        columns: ['server_id'],
        where: "op = 'delete'",
      )).map((r) => r['server_id'] as int?).whereType<int>().toSet();

      // ONE query for all existing rows instead of one per contact
      final ids = contacts.map((c) => c.serverId).whereType<int>().toList();
      final rows = await txn.query(
        'contacts',
        where: 'server_id IN (${List.filled(ids.length, '?').join(',')})',
        whereArgs: ids,
      );
      final existingByServerId = {
        for (final r in rows) r['server_id'] as int: ContactModel.fromMap(r),
      };

      final batch = txn.batch();
      for (final contact in contacts) {
        if (pendingDeletes.contains(contact.serverId)) continue;

        final existing = existingByServerId[contact.serverId];
        if (existing != null && existing.syncStatus != SyncStatus.synced) {
          continue; // keep offline changes
        }

        final model = ContactModel(
          localId: existing?.localId ?? const Uuid().v4(),
          serverId: contact.serverId,
          name: contact.name,
          email: contact.email,
          phoneNo: contact.phoneNo,
          avatarUrl: contact.avatarUrl,
          syncStatus: SyncStatus.synced,
        );

        if (existing == null) {
          batch.insert('contacts', model.toMap());
        } else {
          batch.update(
            'contacts',
            model.toMap(),
            where: 'local_id = ?',
            whereArgs: [existing.localId],
          );
        }
      }
      await batch.commit(noResult: true);
    });
  }
  Future<ContactModel?> getByLocalId(String localId) async {
  final db = await database;
  final rows = await db.query('contacts', where: 'local_id = ?', whereArgs: [localId]);
  return rows.isEmpty ? null : ContactModel.fromMap(rows.first);
}

Future<List<SyncQueueItem>> getDueQueueItems(int now) async {
  final db = await database;
  final rows = await db.query('sync_queue',
      where: 'next_retry_at <= ?', whereArgs: [now], orderBy: 'id');
  return rows.map(SyncQueueItem.fromMap).toList();
}

Future<void> removeQueueItem(int id) async {
  final db = await database;
  await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
}

/// The server accepted [sent]. Mark synced, unless the user edited the
/// contact while the request was in flight (then queue a fresh update).
Future<void> completeSend(SyncQueueItem item, ContactModel sent, int? serverId) async {
  final db = await database;
  await db.transaction((txn) async {
    final rows = await txn.query('contacts',
        where: 'local_id = ?', whereArgs: [item.localId]);
    if (rows.isEmpty) {
      await txn.delete('sync_queue', where: 'id = ?', whereArgs: [item.id]);
      return;
    }
    final current = ContactModel.fromMap(rows.first);
    final newServerId = serverId ?? current.serverId;
    final editedMeanwhile = current.name != sent.name ||
        current.email != sent.email ||
        current.phoneNo != sent.phoneNo;

    if (editedMeanwhile) {
      await txn.update('contacts', {'server_id': newServerId},
          where: 'local_id = ?', whereArgs: [item.localId]);
      await txn.update(
          'sync_queue',
          {'op': 'update', 'server_id': newServerId, 'retry_count': 0, 'next_retry_at': 0},
          where: 'id = ?', whereArgs: [item.id]);
    } else {
      await txn.update('contacts', {'server_id': newServerId, 'sync_status': 'synced'},
          where: 'local_id = ?', whereArgs: [item.localId]);
      await txn.delete('sync_queue', where: 'id = ?', whereArgs: [item.id]);
    }
  });
}

Future<void> recordFailure(SyncQueueItem item, int nextRetryAt,
    {required bool markFailed}) async {
  final db = await database;
  await db.transaction((txn) async {
    await txn.update(
        'sync_queue',
        {'retry_count': item.retryCount + 1, 'next_retry_at': nextRetryAt},
        where: 'id = ?', whereArgs: [item.id]);
    if (markFailed) {
      await txn.update('contacts', {'sync_status': 'failed'},
          where: 'local_id = ?', whereArgs: [item.localId]);
    }
  });
}

Future<void> retryNow(String localId) async {
  final db = await database;
  await db.transaction((txn) async {
    await txn.update('sync_queue', {'retry_count': 0, 'next_retry_at': 0},
        where: 'local_id = ?', whereArgs: [localId]);
    await txn.update('contacts', {'sync_status': 'pending'},
        where: 'local_id = ? AND sync_status = ?', whereArgs: [localId, 'failed']);
  });
}
}
