import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PoService {
  /// industCd에 해당하는 PO 헤더 리스트를 가져옵니다.
  Future<List<Map<String, dynamic>>> selectPoList({DateTime? poDate}) async {
    try {
      final query = <String, dynamic>{
        if (poDate != null) 'poDate': DateFormat('yyyy-MM-dd').format(poDate),
      };

      final Response<List<dynamic>> res = await DioCookieClient.http
          .get<List<dynamic>>('/mobile/idst/po', queryParameters: query);

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
        'selectPoList DioError: ${e.response?.statusCode} ${e.message}',
      );
      return [];
    } catch (e) {
      debugPrint('selectPoList Unexpected error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> selectCnclPoList({
    DateTime? poDate,
  }) async {
    try {
      final query = <String, dynamic>{
        if (poDate != null) 'poDate': DateFormat('yyyy-MM-dd').format(poDate),
      };

      final Response<List<dynamic>> res = await DioCookieClient.http
          .get<List<dynamic>>('/mobile/idst/po/cancel', queryParameters: query);

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
        'selectPoList DioError: ${e.response?.statusCode} ${e.message}',
      );
      return [];
    } catch (e) {
      debugPrint('selectPoList Unexpected error: $e');
      return [];
    }
  }

  /// industCd에 해당하는 PO 아이템 리스트를 필터와 함께 가져옵니다.
  Future<List<Map<String, dynamic>>> selectPoItemList({
    String? partnerNm,
    List<String>? divs,
    List<String>? mainCategories,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final query = <String, dynamic>{
        if (partnerNm != null && partnerNm.isNotEmpty) 'partnerNm': partnerNm,
        if (divs != null && divs.isNotEmpty) 'divs': divs,
        if (mainCategories != null && mainCategories.isNotEmpty)
          'mainCategories': mainCategories,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
      };

      final Response<List<dynamic>> res = await DioCookieClient.http
          .get<List<dynamic>>('/mobile/idst/po/item', queryParameters: query);

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
        'getPoItemList DioError: ${e.response?.statusCode} ${e.message}',
      );
      return [];
    } catch (e) {
      debugPrint('getPoItemList Unexpected error: $e');
      return [];
    }
  }

  Future<void> submitCancel({required String poNo}) async {
    try {
      await DioCookieClient.http.delete('/mobile/idst/po/$poNo');
    } on DioException catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }

  /// 주문 정보를 서버에 제출합니다.
  Future<void> submitOrder({
    required String zipCd,
    required String addr,
    required String addrDtl,
    required DateTime deliRqstDate,
    String? memo,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final payload = <String, dynamic>{
        'zipCd': zipCd,
        'addr': addr,
        'addrDtl': addrDtl,
        'deliRqstDate': DateFormat('yyyy-MM-dd').format(deliRqstDate),
        'memo': memo ?? '',
        'items': items,
      };

      final Response<void> res = await DioCookieClient.http.post<void>(
        '/mobile/idst/po',
        data: payload,
      );

      if (res.statusCode != 200) {
        throw Exception('발주 제출에 실패했습니다. [${res.statusCode}]');
      }
    } on DioException catch (e) {
      debugPrint(
        'submitOrder DioError: ${e.response?.statusCode} ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('submitOrder Unexpected error: $e');
      rethrow;
    }
  }
}
