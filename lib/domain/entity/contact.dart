import 'package:equatable/equatable.dart';
enum SyncStatus { synced, pending, failed }
class Contact extends Equatable{
  final int? id;
  final int? serverId;
  final String name;
  final String? email;
  final String phoneNo;
  final String? avatarUrl;
  final SyncStatus syncStatus;
  const Contact({
    this.id,
    this.serverId,
    required this.name,
    this.email,
    required this.phoneNo,
    this.avatarUrl,
    required this.syncStatus
  });
  @override List<Object?> get props =>
  [id,serverId,name,email,phoneNo,avatarUrl,syncStatus];
}
