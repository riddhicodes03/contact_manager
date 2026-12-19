import 'package:contact_manager/domain/repositories/contact_repository.dart';

class DeleteContact {
  final ContactRepository repository;
  DeleteContact(this.repository);

  Future<void> call(String localId) => repository.deleteContact(localId);
}