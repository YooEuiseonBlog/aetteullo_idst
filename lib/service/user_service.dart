import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class UserService {
  /// POST /mobile/user
  /// 사용자 정보 업데이트
  Future<void> editUser({
    String? userNm,
    required String phone,
    required String email,
    required String passwd,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/user',
        data: {
          if (userNm != null && userNm.isNotEmpty) 'userNm': userNm,
          'phone': phone,
          'email': email,
          'passwd': passwd,
        },
      );
    } on DioException catch (e) {
      debugPrint('updateCustUser Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('updateCustUser unexpected error: $e');
      rethrow;
    }
  }

  /// POST /mobile/idst/user/industry
  /// 사업장 정보 업데이트 (모든 파라미터 옵셔널)
  Future<void> editIndustry({
    String? industNm,
    String? ownerNm,
    String? zipCd,
    String? addr,
    String? addrDtl,
    String? bizPhone,
    String? bizEmail,
    String? fax,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/user/industry',
        data: {
          if (industNm != null && industNm.isNotEmpty) 'industNm': industNm,
          if (ownerNm != null && ownerNm.isNotEmpty) 'ownerNm': ownerNm,
          if (zipCd != null && zipCd.isNotEmpty) 'zipCd': zipCd,
          if (addr != null && addr.isNotEmpty) 'addr': addr,
          if (addrDtl != null && addrDtl.isNotEmpty) 'addrDtl': addrDtl,
          if (bizPhone != null && bizPhone.isNotEmpty) 'bizPhone': bizPhone,
          if (bizEmail != null && bizEmail.isNotEmpty) 'bizEmail': bizEmail,
          if (fax != null && fax.isNotEmpty) 'fax': fax,
        },
      );
    } on DioException catch (e) {
      debugPrint('editIndustry Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('editIndustry unexpected error: $e');
      rethrow;
    }
  }

  /// GET /mobile/user/info/acct
  /// 계좌 정보 조회 (저장된 계좌가 없으면 null 반환)
  Future<Map<String, dynamic>?> getAccountInfo() async {
    try {
      final response = await DioCookieClient.http.get<Map<String, dynamic>>(
        '/mobile/idst/user/acct',
      );
      // 204 No Content 처리 혹은 body가 비어있으면 null
      if (response.statusCode == 204 ||
          response.data == null ||
          response.data!.isEmpty) {
        return null;
      }
      return response.data;
    } on DioException catch (e) {
      debugPrint('getAccountInfo Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getAccountInfo unexpected error: $e');
      rethrow;
    }
  }

  /// POST /mobile/user/info/acct
  /// 계좌 정보 저장/수정
  Future<void> saveAccountInfo({
    required String bankDiv,
    required String bankAcctNo,
    required String acctNm,
  }) async {
    try {
      await DioCookieClient.http.post(
        '/mobile/idst/user/acct',
        data: {'bankDiv': bankDiv, 'bankAcctNo': bankAcctNo, 'acctNm': acctNm},
      );
    } on DioException catch (e) {
      debugPrint('saveAccountInfo Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('saveAccountInfo unexpected error: $e');
      rethrow;
    }
  }
}
