import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:contact_manager/data/local/contact_local_datasource.dart';
import 'package:contact_manager/data/models/sync_queue_item.dart';
import 'package:contact_manager/data/remote/contact_remote_datasource.dart';
import 'package:contact_manager/domain/services/sync_service.dart';
import 'package:dio/dio.dart';

class SyncServiceImpl implements SyncService {
  static const maxRetries = 5;

  final ContactLocalDatasource local;
  final ContactRemoteDatasource remote;
  SyncServiceImpl(this.local, this.remote);

  final _changes = StreamController<void>.broadcast();
  StreamSubscription? _connectionSub;
  Timer? _timer;
  bool _running = false;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  void start() {
    _connectionSub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) flush();
    });
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => flush());
    flush();
  }

  @override
  Future<void> flush() async {
    if (_running) return; // never run two flushes at once (no duplicate sends)
    _running = true;
    var changed = false;
    try {
      final items = await local.getDueQueueItems(
        DateTime.now().millisecondsSinceEpoch,
      );
      for (final item in items) {
        try {
          await _process(item);
          changed = true;
        } on DioException catch (e) {
          if (e.type == DioExceptionType.connectionError) {
            break; // offline: stop, no penalty
          }
          await _fail(item);
          changed = true;
        } catch (_) {
          await _fail(item);
          changed = true;
        }
      }
    } finally {
      _running = false;
      if (changed) _changes.add(null);
    }
  }

  Future<void> _process(SyncQueueItem item) async {
    if (item.op == 'delete') {
      await remote.deleteUser(item.serverId!);
      await local.removeQueueItem(item.id);
      return;
    }

    final contact = await local.getByLocalId(item.localId);
    if (contact == null) {
      await local.removeQueueItem(item.id);
      return;
    }

    if (item.op == 'create') {
      final serverId = await remote.addUser(contact);
      await local.completeSend(item, contact, serverId);
    } else {
      if (contact.serverId != null) {
        await remote.updateUser(contact.serverId!, contact);
      }
      await local.completeSend(item, contact, null);
    }
  }

  Future<void> _fail(SyncQueueItem item) {
    final retries = item.retryCount + 1;
    final delaySeconds = min(
      pow(2, retries).toInt() * 2,
      900,
    ); // 4s, 8s, 16s... max 15 min
    final next = DateTime.now().millisecondsSinceEpoch + delaySeconds * 1000;
    return local.recordFailure(item, next, markFailed: retries >= maxRetries);
  }

  @override
  Future<void> retry(String localId) async {
    await local.retryNow(localId);
    _changes.add(null);
    await flush();
  }

  @override
  void dispose() {
    _connectionSub?.cancel();
    _timer?.cancel();
    _changes.close();
  }
}
