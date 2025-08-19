import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StckService {
  /// itemNmList가 주어지면 OR 조건의 LIKE 필터와 함께 재고 리스트를 가져옵니다.
  Future<List<Map<String, dynamic>>> getStckTotalList({
    List<String>? itemNmList,
  }) async {
    try {
      final res = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/stck',
        queryParameters: (itemNmList != null && itemNmList.isNotEmpty)
            ? {'itemNmList': itemNmList}
            : null,
      );

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
        'getStckTotalList DioError: ${e.response?.statusCode} ${e.message}',
      );
      return [];
    } catch (e) {
      debugPrint('getStckTotalList Unexpected error: $e');
      return [];
    }
  }

  /// stckNo에 해당하는 재고 가격·수량·생산일·유통기한을 업데이트합니다.
  Future<void> updateStckData({
    required int stckNo,
    required double price,
    required double stckQty,
    required DateTime prodDate,
    required DateTime expDate,
  }) async {
    final payload = {
      'price': price,
      'stckQty': stckQty,
      'prodDate': DateFormat('yyyy-MM-dd').format(prodDate),
      'expDate': DateFormat('yyyy-MM-dd').format(expDate),
    };

    try {
      final res = await DioCookieClient.http.put<void>(
        '/mobile/idst/stck/$stckNo',
        data: payload,
      );
      if (res.statusCode != 200 && res.statusCode != 204) {
        throw Exception(
          'Failed to update stock data (status: ${res.statusCode})',
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'updateStckData DioError: ${e.response?.statusCode} ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('updateStckData Unexpected error: $e');
      rethrow;
    }
  }
}
