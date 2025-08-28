import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

class VactService {
  Future<List<Map<String, dynamic>>> selectVactList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/vact',
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }
}
