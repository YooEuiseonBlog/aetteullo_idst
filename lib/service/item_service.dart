import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:flutter/material.dart';

class ItemService {
  Future<List<Map<String, dynamic>>> getItemList({
    String? itemNm,
    List<String>? mainCtgryList,
    List<String>? midCtgryList,
    List<String>? subCtgryList,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (itemNm != null && itemNm.isNotEmpty) {
        queryParameters['itemNm'] = itemNm;
      }
      if (mainCtgryList != null && mainCtgryList.isNotEmpty) {
        queryParameters['mainCtgryList'] = mainCtgryList;
      }
      if (midCtgryList != null && midCtgryList.isNotEmpty) {
        queryParameters['midCtgryList'] = midCtgryList;
      }
      if (subCtgryList != null && subCtgryList.isNotEmpty) {
        queryParameters['subCtgryList'] = subCtgryList;
      }
      if (minPrice != null) {
        queryParameters['minPrice'] = minPrice;
      }
      if (maxPrice != null) {
        queryParameters['maxPrice'] = maxPrice;
      }

      final res = await DioCookieClient.http.get(
        '/mobile/idst/item',
        queryParameters: queryParameters,
      );

      // // 또다른 방법 map + Map.from
      // final items2 = (res.data as List<dynamic>)
      //     .map((e) => Map<String, dynamic>.from(e))
      //     .toList();

      return (res.data as List).cast<Map<String, dynamic>>();
    } on Exception catch (e) {
      debugPrint('ItemService.getItemList error: $e');
      rethrow;
    }
  }
}
