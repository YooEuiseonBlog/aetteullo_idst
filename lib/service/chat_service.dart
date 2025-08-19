import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ChatService {
  Future<List<Map<String, dynamic>>> selectChatRoomList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/chat',
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectChatRoomList ex: $e');
      rethrow;
    }
  }

  Future<void> insertChatRoom({
    required String partnerCd,
    required int partnerId,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/chat',
        data: <String, dynamic>{'partnerCd': partnerCd, 'partnerId': partnerId},
      );
    } on DioException catch (e) {
      debugPrint('inserChatRoom err: $e');
      rethrow;
    }
  }

  Future<void> deleteChatRoom({required int chatRoomId}) async {
    try {
      await DioCookieClient.http.delete('/mobile/idst/chat/$chatRoomId');
    } on DioException catch (e) {
      debugPrint('deleteChatRoom err: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectChatPartnerList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/idst/chat/partner',
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('selectChatPartnerList ex: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectChatContent({
    required int chatRoomId,
  }) async {
    final resp = await DioCookieClient.http.get<List<dynamic>>(
      '/chat/$chatRoomId',
    );
    return (resp.data ?? []).cast<Map<String, dynamic>>();
  }
}
