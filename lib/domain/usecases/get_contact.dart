import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/domain/repositories/contact_repository.dart';

class GetContacts {
  final ContactRepository repository;

  GetContacts(this.repository);

  Future<List<Contact>> call() => repository.getContacts();
}