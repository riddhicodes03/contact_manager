import '../models/contact_model.dart';

import 'package:dio/dio.dart';

class ContactRemoteDatasource {
  final Dio dio;
  ContactRemoteDatasource(this.dio);
  Future<(List<ContactModel>, int)> fetchPage(int skip) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/users',
      queryParameters: {'limit': 20, 'skip': skip},
    );
    final data = response.data!;
    final contacts = (data['users'] as List)
        .map((json) => ContactModel.fromJSON(json as Map<String, dynamic>))
        .toList();
    return (contacts, data['total'] as int);   
  }
}
