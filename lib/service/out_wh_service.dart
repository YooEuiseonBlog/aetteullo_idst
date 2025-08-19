import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class OutWhService {
  Future<List<Map<String, dynamic>>> selectFixSoItemList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/outwh',
      );
      return (resp.data ?? []).cast();
    } on DioException catch (e) {
      debugPrint('selectFixSoItemList:$e');
      rethrow;
    }
  }

  /// itemIds 리스트로 재고 조회
  Future<Map<int, List<Map<String, dynamic>>>> selectStckList({
    required List<int> itemIds,
  }) async {
    // 1) 빈 리스트면 빈 맵
    if (itemIds.isEmpty) return {};

    try {
      // Spring 쪽 @RequestParam("itemIds") 이므로 queryParameters 키는 "itemIds" 로 맞춥니다.
      final resp = await DioCookieClient.http.get<Map<String, dynamic>>(
        '/mobile/idst/outwh/stck',
        queryParameters: {'itemIds': itemIds},
      );

      final raw = resp.data ?? <String, dynamic>{};
      // 서버에서 받은 Map<String, dynamic> → Map<int, List<Map<String,dynamic>>>
      return raw.map<int, List<Map<String, dynamic>>>((key, value) {
        final id = int.parse(key);
        final list = (value as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        return MapEntry(id, list);
      });
    } on DioException catch (e) {
      debugPrint('selectStckList error: $e');
      rethrow;
    }
  }

  Future<void> submitOutWhList({
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) throw Exception('items에 data가 없습니다.');
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/outwh',
        data: {'items': items},
      );
    } on DioException catch (e) {
      debugPrint('submitOutWhList error: $e');
      rethrow;
    }
  }
}
