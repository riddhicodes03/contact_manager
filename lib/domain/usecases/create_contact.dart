import 'package:uuid/uuid.dart';
import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/domain/repositories/contact_repository.dart';

class CreateContact {
  final ContactRepository repository;
  CreateContact(this.repository);

  Future<void> call({required String name, String? email, String? phone}) {
    return repository.createContact(
      Contact(
        localId: const Uuid().v4(),
        name: name.trim(),
        email: email?.trim(),
        phoneNo: phone?.trim() ?? '',
        syncStatus: SyncStatus.pending,
      ),
    );
  }
}
