import 'package:contact_manager/data/sync/sync_service_impl.dart';
import 'package:contact_manager/domain/repositories/contact_repository.dart';
import 'package:contact_manager/data/repositories/contact_repository_impl.dart';
import 'package:contact_manager/data/local/contact_local_datasource.dart';
import 'package:contact_manager/data/remote/contact_remote_datasource.dart';
import 'package:contact_manager/domain/services/sync_service.dart';
import 'package:contact_manager/domain/usecases/create_contact.dart';
import 'package:contact_manager/domain/usecases/delete_contact.dart';
import 'package:contact_manager/domain/usecases/get_contact.dart';
import 'package:contact_manager/domain/usecases/load_contacts.dart';
import 'package:contact_manager/domain/usecases/update_contact.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  ),
);
final remoteProvider = Provider(
  (ref) => ContactRemoteDatasource(ref.watch(dioProvider)),
);
final localProvider = Provider((ref) => ContactLocalDatasource());

final repositoryProvider = Provider<ContactRepository>(
  (ref) => ContactRepositoryImpl(
    ref.watch(remoteProvider),
    ref.watch(localProvider),
  ),
);

final getContactsProvider = Provider(
  (ref) => GetContacts(ref.watch(repositoryProvider)),
);

final loadContactsProvider = Provider(
  (ref) => LoadContactsPage(ref.watch(repositoryProvider)),
);
final createContactsProvider =  Provider(
  (ref) => CreateContact(ref.watch(repositoryProvider)),
);
final updateContactProvider =  Provider(
  (ref) => UpdateContact(ref.watch(repositoryProvider)),
);
final deleteContactProvider =  Provider(
  (ref) => DeleteContact(ref.watch(repositoryProvider)),
);
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncServiceImpl(ref.watch(localProvider), ref.watch(remoteProvider));
  ref.onDispose(service.dispose);
  return service;
});
