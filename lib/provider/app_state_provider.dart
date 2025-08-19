import 'package:aetteullo_idst/provider/common/generic_provider.dart';
import 'package:aetteullo_idst/provider/model/app_state.dart';

/// AppState 모델을 관리하는 Provider
class AppStateProvider extends GenericProvider<AppState> {
  AppStateProvider() : super(const AppState());

  // ─────────────────────────────────────────────────────────────────────
  // 장바구니 관련
  /// 장바구니 개수 설정
  void setBasketCount(int count) {
    state = state.copyWith(basketCount: count);
  }

  /// 장바구니 개수 증가
  void addBasket(int qty) {
    state = state.copyWith(basketCount: state.basketCount + qty);
  }

  /// 장바구니 개수 감소
  void removeBasket(int qty) {
    final newCount = (state.basketCount - qty)
        .clamp(0, double.infinity)
        .toInt();
    state = state.copyWith(basketCount: newCount);
  }

  // ─────────────────────────────────────────────────────────────────────
  // 알림 관련
  /// 알림 개수 설정
  void setNotificationCount(int count) {
    state = state.copyWith(notificationCount: count);
  }

  /// 알림 개수 1 증가
  void incrementNotification() {
    state = state.copyWith(notificationCount: state.notificationCount + 1);
  }

  /// 알림 개수 0으로 초기화
  void clearNotification() {
    state = state.copyWith(notificationCount: 0);
  }

  // ─────────────────────────────────────────────────────────────────────
  // 네비게이션 인덱스
  /// 하단 네비게이션 인덱스 설정
  void setNavIndex(int index) {
    state = state.copyWith(navIndex: index);
  }

  // ─────────────────────────────────────────────────────────────────────
  // 카테고리 관련 (Categories 모델 사용)
  /// 전체 Categories 대체
  void setCategories(Categories categories) {
    state = state.copyWith(ctgry: categories);
  }

  /// main 카테고리 교체
  void updateMainCategories(List<String> list) {
    state = state.copyWith(ctgry: state.ctgry.copyWith(mainCtgry: list));
  }

  /// mid 카테고리 교체
  void updateMidCategories(List<String> list) {
    state = state.copyWith(ctgry: state.ctgry.copyWith(midCtgry: list));
  }

  /// sub 카테고리 교체
  void updateSubCategories(List<String> list) {
    state = state.copyWith(ctgry: state.ctgry.copyWith(subCtgry: list));
  }

  /// main 항목 추가
  void addMainCategory(String item) {
    final cur = state.ctgry.mainCtgry;
    if (!cur.contains(item)) {
      updateMainCategories([...cur, item]);
    }
  }

  /// main 항목 제거
  void removeMainCategory(String item) {
    updateMainCategories(
      state.ctgry.mainCtgry.where((c) => c != item).toList(),
    );
  }

  /// mid 항목 추가
  void addMidCategory(String item) {
    final cur = state.ctgry.midCtgry;
    if (!cur.contains(item)) {
      updateMidCategories([...cur, item]);
    }
  }

  /// mid 항목 제거
  void removeMidCategory(String item) {
    updateMidCategories(state.ctgry.midCtgry.where((c) => c != item).toList());
  }

  /// sub 항목 추가
  void addSubCategory(String item) {
    final cur = state.ctgry.subCtgry;
    if (!cur.contains(item)) {
      updateSubCategories([...cur, item]);
    }
  }

  /// sub 항목 제거
  void removeSubCategory(String item) {
    updateSubCategories(state.ctgry.subCtgry.where((c) => c != item).toList());
  }

  /// 모든 카테고리 초기화
  void clearCategories() {
    state = state.copyWith(ctgry: const Categories());
  }

  // ─────────────────────────────────────────────────────────────────────
  // ComCode 리스트 읽기/삭제 전용 메서드

  /// 1. 전체 코드 테이블을 한 번에 설정
  void setAllComCodes(Map<String, List<ComCode>> codes) {
    state = state.copyWith(comCodes: codes);
  }

  /// 2. 특정 코드(keyName)에 해당하는 리스트만 업데이트
  void updateComCode(String codeName, List<ComCode> list) {
    final newMap = Map<String, List<ComCode>>.from(state.comCodes);
    newMap[codeName] = list;
    state = state.copyWith(comCodes: newMap);
  }

  /// 3. 전체 comCodes 맵 초기화
  void clearAllComCodes() {
    state = state.copyWith(comCodes: const {});
  }

  /// 4. 특정 키의 comCodes 리스트만 초기화(삭제)
  void clearComCode(String codeName) {
    if (state.comCodes.containsKey(codeName)) {
      final newMap = Map<String, List<ComCode>>.from(state.comCodes);
      newMap.remove(codeName);
      state = state.copyWith(comCodes: newMap);
    }
  }

  /// 배송업체(raw Map) 리스트 설정
  void setDeliComList(List<Map<String, dynamic>> list) {
    state = state.copyWith(deliComList: list);
  }

  /// 배송업체 리스트 초기화
  void clearDeliComList() {
    state = state.copyWith(deliComList: const []);
  }
}
