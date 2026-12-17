import "package:contact_manager/domain/entity/contact.dart";
class ContactModel extends Contact{
    const ContactModel({
    required super.id,
    super.serverId,
    required super.name,
    super.email,
    required super.phoneNo,
    super.avatarUrl,
    required super.syncStatus,
  });
 Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serverId': serverId,
      'name': name,
      'email': email,
      'phoneNo': phoneNo,
      'avatarUrl': avatarUrl,
      'syncStatus' : syncStatus,
    };
  }

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id:map['id'],
      serverId:map['serverId'],
      name:map['name'],
      email:map['email'],
      phoneNo:map['phoneNo'],
      avatarUrl: map['avatarUrl'],
      syncStatus: map['syncStatus'],
    );
}
  }

