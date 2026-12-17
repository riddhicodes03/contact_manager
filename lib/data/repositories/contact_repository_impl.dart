import 'package:contact_manager/data/local/contact_local_datasource.dart';
import 'package:contact_manager/data/remote/contact_remote_datasource.dart';
import 'package:contact_manager/domain/repositories/contact_repository.dart';
import 'package:contact_manager/domain/entity/contact.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDatasource local;
  final ContactRemoteDatasource remote;

  ContactRepositoryImpl(this.remote, this.local);
  @override
  Future<(int fetched, int local)> loadPage(int skip) async {
    final (contacts, total) = await remote.fetchPage(skip);
    await local.upsertFromRemote(contacts);
    return (contacts.length, total);
  }

  @override
  Future<List<Contact>> getContacts() {
    return local.getContacts();
  }
}
