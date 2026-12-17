import 'package:contact_manager/domain/entity/contact.dart';

abstract class ContactRepository {
  Future<(int fetched, int total)> loadPage(int skip);
  Future<List<Contact>> getContacts();
}
