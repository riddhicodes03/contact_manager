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
      onCreate: (db, version) => db.execute('''
        CREATE TABLE contacts(
        local_id TEXT PRIMARY KEY,
        server_id INTEGER UNIQUE,
        name TEXT NOT NULL,
        email TEXT,
        phone_no TEXT,
        avatar_url TEXT,
        sync_status TEXT NOT NULL
        )
        '''),
    );
  }

  Future<List<ContactModel>> getContacts() async {
    final db = await database;
    final contactMaps = await db.query('contacts');
    return contactMaps.map((map) => ContactModel.fromMap(map)).toList();
  }

  Future<void> upsertFromRemote(List<ContactModel> contacts) async {
    final db = await database;

    for (final contact in contacts) {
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
