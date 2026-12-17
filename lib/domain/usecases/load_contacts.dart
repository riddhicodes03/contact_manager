import 'package:contact_manager/domain/repositories/contact_repository.dart';

class LoadContactsPage {
  final ContactRepository repository;

  LoadContactsPage(this.repository);

  Future<(int fetched, int total)> call(int skip) => repository.loadPage(skip);
}