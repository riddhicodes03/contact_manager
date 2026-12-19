abstract class SyncService {
  Stream<void> get changes;
  void start();
  Future<void> flush();
  Future<void> retry(String localId);
  void dispose();
}