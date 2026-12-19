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

  Map<String, dynamic> _body(ContactModel c) {
    final parts = c.name.trim().split(' ');
    return {
      'firstName': parts.first,
      'lastName': parts.skip(1).join(' '),
      'email': c.email,
      'phone': c.phoneNo,
    };
  }

  Future<int> addUser(ContactModel c) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/users/add',
      data: _body(c),
    );
    return res.data!['id'] as int;
  }

  Future<void> updateUser(int serverId, ContactModel c) async {
    try {
      await dio.put('/users/$serverId', data: _body(c));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return; // simulated server: id may not exist
      } 
      rethrow;
    }
  }

  Future<void> deleteUser(int serverId) async {
    try {
      await dio.delete('/users/$serverId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return; // already gone = success
      }
      rethrow;
    }
  }
}
