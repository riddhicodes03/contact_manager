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
      'phoneNo': phoneNo,
      'avatarUrl': avatarUrl,
      'sync_status': syncStatus,
    };
  }

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      localId: map['local_id'],
      serverId: map['server_id'],
      name: map['name'],
      email: map['email'],
      phoneNo: map['phoneNo'],
      avatarUrl: map['avatarUrl'],
      syncStatus: map['syncStatus'],
    );
  }
}
