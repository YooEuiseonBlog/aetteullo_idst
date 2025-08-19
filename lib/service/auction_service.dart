import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class AuctionService {
  Future<List<Map<String, dynamic>>> selectAuctionItemList({
    String? itemNm,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        if (itemNm != null) 'itemNm': itemNm,
      };
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/auction',
        queryParameters: queryParameters,
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectAuctionITemList dio ex: $e');
      return [];
    }
  }

  /// 2) 가상 창고 맵 조회
  /// GET /mobile/idst/auction/vwh
  Future<Map<int, String>> selectVWhMap() async {
    final resp = await DioCookieClient.http.get<Map<String, dynamic>>(
      '/mobile/idst/auction/vwh',
    );
    final data = resp.data ?? <String, dynamic>{};

    // String key → int, dynamic value → String
    final result = <int, String>{};
    data.forEach((k, v) {
      final key = int.tryParse(k);
      if (key != null) {
        result[key] = v?.toString() ?? '';
      }
    });
    return result;
  }

  /// 3) 파트너(운송사) 맵 조회
  /// GET /mobile/idst/auction/vptnr?actnYn=Y
  Future<Map<String, String>> selectVPtnrMap({String? actnYn}) async {
    final resp = await DioCookieClient.http.get<Map<String, dynamic>>(
      '/mobile/idst/auction/vptnr',
      queryParameters: {
        if (actnYn != null && actnYn.isNotEmpty) 'actnYn': actnYn,
      },
    );
    final data = resp.data ?? <String, dynamic>{};
    // dynamic value → String
    return data.map((k, v) => MapEntry(k, v?.toString() ?? ''));
  }

  Future<void> submitAuction({
    required int itemId,
    String? vPtnrId,
    String? vPtnrNm,
    required double qty,
    required double price,
  }) async {
    final payload = <String, dynamic>{
      'itemId': itemId,
      'vPtnrId': vPtnrId,
      'vPtnrNm': vPtnrNm,
      'qty': qty,
      'price': price,
    };
    try {
      await DioCookieClient.http.post('/mobile/idst/auction', data: payload);
    } on DioException catch (e) {
      debugPrint('submitAuction ex: $e');
      rethrow;
    }
  }
}
