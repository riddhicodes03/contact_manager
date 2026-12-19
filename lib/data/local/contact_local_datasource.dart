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
    final contactMaps = await db.query('contacts');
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
    final db = await database;
    final pendingDeletes = (await db.query(
      'sync_queue',
      columns: ['server_id'],
      where: "op = 'delete'",
    )).map((r) => r['server_id'] as int).toSet();
    for (final contact in contacts) {
      if (pendingDeletes.contains(contact.serverId)) continue;
      final rows = await db.query(
        'contacts',
        where: 'server_id = ?',
        whereArgs: [contact.serverId],
      );
      final existing = rows.isEmpty ? null : ContactModel.fromMap(rows.first);
      final model = ContactModel(
        localId: existing?.localId ?? const Uuid().v4(),
        serverId: contact.serverId,
        name: contact.name,
        email: contact.email,
        phoneNo: contact.phoneNo,
        avatarUrl: contact.avatarUrl,
        syncStatus: SyncStatus.synced,
      );

      if (rows.isEmpty) {
        await db.insert('contacts', model.toMap());
      } else {
        if (existing?.syncStatus == SyncStatus.synced) {
          await db.update(
            'contacts',
            model.toMap(),
            where: 'local_id=?',
            whereArgs: [existing!.localId],
          );
        }
      }
    }
  }
}
