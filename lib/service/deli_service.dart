import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DeliService {
  Future<List<Map<String, dynamic>>> selectDeliList({
    DateTime? deliDate,
  }) async {
    final query = <String, dynamic>{};
    if (deliDate != null) {
      query['deliDate'] = DateFormat('yyyy-MM-dd').format(deliDate);
    }
    try {
      final Response resp = await DioCookieClient.http.get(
        '/mobile/idst/deli',
        queryParameters: query,
      );
      final rawList = resp.data as List<dynamic>;
      return rawList.cast<Map<String, dynamic>>();
    } catch (e, stack) {
      // 실패 시 빈 리스트 반환 및 로그 출력
      debugPrint('selectDeliList failed: $e');
      debugPrintStack(stackTrace: stack);
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> selectOutWhPartnerList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/deli/partner',
      );
      return resp.data?.cast<Map<String, dynamic>>() ?? [];
    } on Exception catch (e) {
      debugPrint('outWhPartner err: $e');
      return [];
    }
  }

  /// 신규 배송업체 등록 (결과를 반환하지 않고 예외만 던집니다)
  Future<void> saveDeliCom({
    required String deliComNm,
    required String deliComDiv,
    required String ownerNm,
    required String phone,
  }) async {
    final payload = {
      'deliComNm': deliComNm,
      'deliComDiv': deliComDiv,
      'ownerNm': ownerNm,
      'phone': phone,
    };
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/deli/deliCom',
        data: payload,
      );
    } on DioException catch (e) {
      debugPrint(
        'insertDeliCom failed: ${e.response?.statusCode} ${e.message}',
      );
      // 필요하다면 사용자에게 보여줄 커스텀 예외로 변환하거나
      // 그냥 로그만 남기고 무시할 수도 있습니다.
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectOutWhList({
    required String partnerCd,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      queryParameters['partnerCd'] = partnerCd;

      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/deli/outWh',
        queryParameters: queryParameters,
      );

      return resp.data!.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('dio error: $e');
      return [];
    } on Exception catch (e) {
      debugPrint('etc error: $e');
      return [];
    }
  }

  Future<void> insertDeli({
    required Map<String, dynamic> deliHMap,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final payload = <String, dynamic>{...deliHMap, 'items': items};

      await DioCookieClient.http.post('/mobile/idst/deli', data: payload);
    } on DioException catch (e) {
      debugPrint('insertDeil dio ex: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectResDeliList({
    DateTime? deliDate,
  }) async {
    var query = <String, dynamic>{};
    if (deliDate != null) {
      query['deliDate'] = DateFormat('yyyy-MM-dd').format(deliDate);
    }

    final resp = await DioCookieClient.http.get<List<dynamic>>(
      '/mobile/idst/deli/res',
      queryParameters: query,
    );
    return (resp.data ?? []).cast();
  }

  Future<List<Map<String, dynamic>>> selectResRtnList({
    DateTime? deliDate,
  }) async {
    var query = <String, dynamic>{};
    if (deliDate != null) {
      query['deliDate'] = DateFormat('yyyy-MM-dd').format(deliDate);
    }

    final resp = await DioCookieClient.http.get<List<dynamic>>(
      '/mobile/idst/deli/res/rtn',
      queryParameters: query,
    );
    return (resp.data ?? []).cast();
  }

  Future<void> submitFix({
    required String deliCd,
    required String partnerCd,
    int? whCd,
    required Map<String, dynamic> item,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/deli/res',
        data: <String, dynamic>{
          'deliCd': deliCd,
          'partnerCd': partnerCd,
          'whCd': whCd,
          'item': item,
        },
      );
    } on DioException catch (e) {
      debugPrint('submitFix err: $e');
      rethrow;
    }
  }

  Future<void> submitRtn({
    required String deliCd,
    required String partnerCd,
    int? whCd,
    required Map<String, dynamic> item,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/deli/res/rtn',
        data: <String, dynamic>{
          'deliCd': deliCd,
          'partnerCd': partnerCd,
          'whCd': whCd,
          'item': item,
        },
      );
    } on DioException catch (e) {
      debugPrint('submitFix err: $e');
      rethrow;
    }
  }

  Future<void> updateDeliStat({
    required String deliCd,
    required String stat,
  }) async {
    try {
      await DioCookieClient.http.put(
        '/mobile/idst/deli/stat',
        data: <String, dynamic>{'deliCd': deliCd, 'stat': stat},
      );
    } on DioException catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }
}
