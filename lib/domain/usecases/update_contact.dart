
import 'package:contact_manager/domain/entity/contact.dart';
import 'package:contact_manager/domain/repositories/contact_repository.dart';
class UpdateContact {
  final ContactRepository repository;
  UpdateContact(this.repository);

  Future<void> call(Contact c) => repository.updateContact(Contact(
        localId: c.localId,
        serverId: c.serverId,
        name: c.name.trim(),
        email: c.email?.trim(),
        phoneNo: c.phoneNo.trim(),
        avatarUrl: c.avatarUrl,
        syncStatus: SyncStatus.pending,
      ));
}