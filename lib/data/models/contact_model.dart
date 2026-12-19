import 'package:contact_manager/domain/entity/contact.dart';

class ContactModel extends Contact {
  const ContactModel({
    required super.localId,
    super.serverId,
    required super.name,
    super.email,
    required super.phoneNo,
    super.avatarUrl,
    required super.syncStatus,
  });
  Map<String, dynamic> toMap() {
    return {
      'local_id': localId,
      'server_id': serverId,
      'name': name,
      'email': email,
      'phone_no': phoneNo,
      'avatar_url': avatarUrl,
      'sync_status': syncStatus.name,
    };
  }

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      localId: map['local_id'],
      serverId: map['server_id'],
      name: map['name'],
      email: map['email'],
      phoneNo: map['phone_no'],
      avatarUrl: map['avatar_url'],
      syncStatus: SyncStatus.values.byName(map['sync_status'] as String),
    );
  }
  factory ContactModel.fromJSON(Map<String, dynamic> json) {
    final firstName = json['firstName'] as String? ?? '';
    final lastName = json['lastName'] as String? ?? '';

    return ContactModel(
      localId: '', // real UUID is assigned in upsertFromRemote
      serverId: json['id'] as int,
      name: '$firstName $lastName'.trim(),
      email: json['email'] as String?,
      phoneNo: json['phone'] as String,
      avatarUrl: json['image'] as String?,
      syncStatus: SyncStatus.synced,
    );
  }
  factory ContactModel.fromEntity(Contact c) => ContactModel(
      localId: c.localId,
      serverId: c.serverId,
      name: c.name,
      email: c.email,
      phoneNo: c.phoneNo,
      avatarUrl: c.avatarUrl,
      syncStatus: c.syncStatus,
    );
}
