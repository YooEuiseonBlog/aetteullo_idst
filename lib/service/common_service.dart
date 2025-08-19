import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/provider/model/app_state.dart';
import 'package:aetteullo_idst/provider/model/user.dart';
import 'package:aetteullo_idst/provider/user_provider.dart';
import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// 자바 HomeController의 '/api/v1/mobile/home/orderHistList' 엔드포인트와 통신하는 API 서비스 클래스
class CommonService {
  Future<int> _fetchBkCnt() async {
    final response = await DioCookieClient.http.get('/mobile/basket/count');
    if (response.statusCode == 200) {
      return (response.data as Map<String, dynamic>)['count'] as int;
    }
    throw Exception(
      'Failed to fetch basket count: HTTP ${response.statusCode}',
    );
  }

  Future<User> _fetchUser() async {
    try {
      final response = await DioCookieClient.http.get('/mobile/idst/user');
      return User.fromJson(response.data);
    } catch (e) {
      debugPrint('_fetchUser error: $e');
      rethrow;
    }
  }

  Future<int> _fetchNotificationCnt() async {
    final resp = await DioCookieClient.http.get(
      '/mobile/home/getNotificationCnt',
    );
    if (resp.statusCode == 200) {
      return (resp.data as Map<String, dynamic>)['notificationCnt'] as int;
    }
    throw Exception(
      'Failed to fetch notification count: HTTP ${resp.statusCode}',
    );
  }

  // ──────────────── Basket Count ────────────────

  /// Provider에서 basketCount를 watch로 구독하여 반환 (실패 시 0)
  int getBkCnt(BuildContext context) {
    try {
      return context.watch<AppStateProvider>().state.basketCount;
    } catch (e) {
      debugPrint('[CommonService.getBkCnt] Error: $e');
      return 0;
    }
  }

  /// 서버에서 basketCount를 가져와 Provider에 저장
  Future<void> updateBasketCount(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      final bkCnt = await _fetchBkCnt();
      if (context.mounted) {
        context.read<AppStateProvider>().setBasketCount(bkCnt);
      }
    } catch (e) {
      debugPrint('[CommonService.updateBasketCount] $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('장바구니 수 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    }
  }

  // ──────────────── User Data ────────────────

  /// Provider에서 currentUser를 watch로 구독하여 반환 (실패 시 empty())
  User getCurrentUser(BuildContext context, {bool showErrorMsg = true}) {
    try {
      if (context.mounted) {
        return context.watch<UserProvider>().user;
      }
    } catch (e) {
      debugPrint('[CommonService.getCurrentUser] Error: $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('현재 사용자 정보를 가져오는데 실패했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return User.empty();
    }

    // mounted가 false일 때도 빈 사용자 객체를 리턴하도록 보장
    return User.empty();
  }

  /// 서버에서 최신 사용자 정보 가져와 Provider에 반영
  Future<void> updateAndSetCurrentUser(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      final user = await _fetchUser();
      if (context.mounted) {
        context.read<UserProvider>().setUser(user);
      }
    } catch (e) {
      debugPrint('[CommonService.updateAndSetCurrentUser] $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('사용자 정보 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    }
  }

  // ──────────────── Navigation Index ────────────────

  /// Provider에서 navIndex를 watch로 구독하여 반환 (실패 시 0)
  int getNavIndex(BuildContext context) {
    try {
      return context.watch<AppStateProvider>().state.navIndex;
    } catch (e) {
      debugPrint('[CommonService.getNavIndex] Error: $e');
      return 0;
    }
  }

  /// Provider에 navIndex를 저장
  void setNavIndex(BuildContext context, int index) {
    try {
      context.read<AppStateProvider>().setNavIndex(index);
    } catch (e) {
      debugPrint('[CommonService.setNavIndex] Error: $e');
    }
  }

  /// 서버에서 notificationCnt를 받아 Provider에 저장
  Future<void> updateNotificationCount(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      final cnt = await _fetchNotificationCnt();
      if (context.mounted) {
        context.read<AppStateProvider>().setNotificationCount(cnt);
      }
    } catch (e) {
      debugPrint('[CommonService.updateNotificationCount] $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('알림 수 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    }
  }

  /// Provider에서 notificationCount를 watch로 구독하여 반환 (실패 시 0)
  int getNotificationCount(BuildContext context) {
    try {
      return context.watch<AppStateProvider>().state.notificationCount;
    } catch (e) {
      debugPrint('[CommonService.getNotificationCount] $e');
      return 0;
    }
  }

  /// GET /mobile/comm/bank
  /// 은행 코드 및 명칭 리스트 조회
  Future<List<Map<String, dynamic>>> getBankInfo() async {
    try {
      final response = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/comm/bank',
      );
      return response.data!
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on DioException catch (e) {
      debugPrint('getBankInfo Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getBankInfo unexpected error: $e');
      rethrow;
    }
  }

  /// GET /mobile/comm/depositType
  /// 예치금 구분 리스트 조회
  Future<List<Map<String, dynamic>>> getDepositType() async {
    try {
      final response = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/comm/depositType',
      );
      return response.data!
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on DioException catch (e) {
      debugPrint('getDepositType Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getDepositType unexpected error: $e');
      rethrow;
    }
  }

  /// GET /mobile/comm/payType
  /// 예치금 구분 리스트 조회
  Future<List<Map<String, dynamic>>> getPayType() async {
    try {
      final response = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/comm/payType',
      );
      return response.data!
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on DioException catch (e) {
      debugPrint('getDepositType Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getDepositType unexpected error: $e');
      rethrow;
    }
  }

  Future<Map<String, List<String>>> _getCategories() async {
    final res = await DioCookieClient.http.get<dynamic>('/mobile/comm/ctgry');
    // 1) 전체 응답을 Map<String,dynamic> 으로 캐스팅
    final data = res.data as Map<String, dynamic>;

    // 2) 각 key 에 해당하는 value(List<dynamic>) 를 List<String> 으로 변환
    final mainCtgry = List<String>.from(data['mainCtgry'] ?? <dynamic>[]);
    final midCtgry = List<String>.from(data['midCtgry'] ?? <dynamic>[]);
    final subCtgry = List<String>.from(data['subCtgry'] ?? <dynamic>[]);

    // 3) 원하는 타입으로 맵을 만들어 반환
    return {'mainCtgry': mainCtgry, 'midCtgry': midCtgry, 'subCtgry': subCtgry};
  }

  /// 서버에서 카테고리 맵을 가져와 Provider에 반영
  Future<void> updateCategories(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      // 1) 서버 호출
      final resCategories = await _getCategories();
      final categories = Categories.fromJson(resCategories);
      // 2) Provider에 저장
      if (context.mounted) {
        context.read<AppStateProvider>().setCategories(categories);
      }
    } on DioException catch (e) {
      debugPrint('[CommonService.updateCategories] Dio error: ${e.message}');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('카테고리 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    } catch (e) {
      debugPrint('[CommonService.updateCategories] unexpected error: $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('카테고리 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// GET /mobile/comm/stat
  /// 상태 코드 그룹 전체를 가져와 Map<String, List<ComCode>>로 변환
  Future<Map<String, List<ComCode>>> _fetchStatCodes() async {
    final resp = await DioCookieClient.http.get<Map<String, dynamic>>(
      '/mobile/comm/stat',
    );
    final data = resp.data ?? {};
    final result = <String, List<ComCode>>{};
    data.forEach((group, rawList) {
      final list = (rawList as List<dynamic>)
          .map((e) => ComCode.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      result[group] = list;
    });
    return result;
  }

  /// Provider에 stat 코드들을 일괄 업데이트
  Future<void> updateStatCodes(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      final statMap = await _fetchStatCodes();
      if (!context.mounted) return;
      final provider = context.read<AppStateProvider>();
      statMap.forEach((group, list) {
        provider.updateComCode(group, list);
      });
    } catch (e) {
      debugPrint('[CommonService.updateStatCodes] $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('상태 코드 업데이트 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    }
  }

  /// GET /mobile/comm/deliCom
  /// 배송 업체 리스트 조회
  Future<List<Map<String, dynamic>>> _getDeliComList() async {
    try {
      final response = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/comm/deliCom',
      );
      return response.data!
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on DioException catch (e) {
      debugPrint('getDeliComList Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getDeliComList unexpected error: $e');
      rethrow;
    }
  }

  /// 서버에서 배송 업체 리스트를 가져와 Provider에 저장
  Future<void> updateDeliComList(
    BuildContext context, {
    bool showErrorMsg = true,
  }) async {
    try {
      final list = await _getDeliComList();
      if (context.mounted) {
        context.read<AppStateProvider>().setDeliComList(list);
      }
    } on DioException catch (e) {
      debugPrint('[CommonService.updateDeliComList] Dio error: ${e.message}');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('배송 업체 리스트 로드 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        rethrow;
      }
    } catch (e) {
      debugPrint('[CommonService.updateDeliComList] unexpected error: $e');
      if (showErrorMsg && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('배송 업체 리스트 로드 중 오류가 발생했습니다.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
