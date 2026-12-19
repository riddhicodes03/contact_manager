class SyncQueueItem {
  final int id;
  final String localId;
  final int? serverId;
  final String op; // create | update | delete
  final int retryCount;

  const SyncQueueItem({
    required this.id,
    required this.localId,
    this.serverId,
    required this.op,
    required this.retryCount,
  });

  factory SyncQueueItem.fromMap(Map<String, dynamic> m) => SyncQueueItem(
        id: m['id'] as int,
        localId: m['local_id'] as String,
        serverId: m['server_id'] as int?,
        op: m['op'] as String,
        retryCount: m['retry_count'] as int,
      );
}