import 'package:equatable/equatable.dart';
enum SyncStatus { synced, pending, failed }
class Contact extends Equatable{
  final String? localId;
  final String? serverId;
  final String name;
  final String? email;
  final String phoneNo;
  final String? avatarUrl;
  final SyncStatus syncStatus;
  const Contact({
    this.localId,
    this.serverId,
    required this.name,
    this.email,
    required this.phoneNo,
    this.avatarUrl,
    required this.syncStatus
  });
  @override List<Object?> get props =>
  [localId,serverId,name,email,phoneNo,avatarUrl,syncStatus];
}
