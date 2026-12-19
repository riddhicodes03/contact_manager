import 'package:contact_manager/domain/entity/contact.dart';

abstract class ContactRepository {
  Future<(int fetched, int total)> loadPage(int skip);
  Future<List<Contact>> getContacts();
  Future<void> createContact(Contact contact);
Future<void> updateContact(Contact contact);
Future<void> deleteContact(String localId);
}
