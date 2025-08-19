import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SoService {
  Future<List<Map<String, dynamic>>> getSoList({DateTime? soDate}) async {
    final params = <String, dynamic>{};

    if (soDate != null) {
      // yyyy-MM-dd 형식으로 변환
      params['soDate'] = DateFormat('yyyy-MM-dd').format(soDate);
    }
    final res = await DioCookieClient.http.get<List<dynamic>>(
      '/mobile/idst/so',
      queryParameters: params.isEmpty ? null : params,
    );

    return (res.data ?? <dynamic>[]).cast<Map<String, dynamic>>();
  }

  /// 수주확정(receipt) 처리
  /// POST /mobile/idst/so/{soNo}
  Future<void> fixSo({required String soNo}) async {
    try {
      await DioCookieClient.http.post('/mobile/idst/so/$soNo');
    } on DioException catch (e) {
      debugPrint('fixSo error: $e');
      rethrow;
    }
  }

  /// 수주확정(receipt) 처리
  /// POST /mobile/idst/so/{soNo}
  Future<void> rejectSo({required String soNo}) async {
    try {
      await DioCookieClient.http.delete('/mobile/idst/so/$soNo');
    } on DioException catch (e) {
      debugPrint('rejectSo error: $e');
      rethrow;
    }
  }

  /// 재고 목록 조회
  /// GET /mobile/idst/stck?itemId={itemId}
  Future<List<Map<String, dynamic>>> selectStckList({
    required int itemId,
  }) async {
    try {
      final res = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/so/stck',
        queryParameters: {'itemId': itemId},
      );
      // 최상위 List → List<Map<String, dynamic>> 로 캐스팅
      final rawList = (res.data ?? []).cast<Map<String, dynamic>>();
      return rawList;
    } on DioException catch (e) {
      debugPrint('getStckList error: $e');
      rethrow;
    }
  }

  /// 출고 요청 처리
  Future<void> registerOutWh({
    required String soNo,
    required int soSeq,
    required int itemId,
    required List<Map<String, dynamic>> stocks,
  }) async {
    final payload = <String, dynamic>{
      'soNo': soNo,
      'soSeq': soSeq,
      'itemId': itemId,
      'stocks': stocks,
    };

    try {
      await DioCookieClient.http.post<void>(
        '/mobile/idst/so/out',
        data: payload,
      );
    } on DioException catch (e) {
      debugPrint('registerOutWh error: $e');
      rethrow;
    }
  }
}
