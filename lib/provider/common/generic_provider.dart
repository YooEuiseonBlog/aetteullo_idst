import 'package:flutter/foundation.dart';

/// T 타입의 상태를 저장·갱신하고, 변경 시 notifyListeners()를 호출하는
/// 제네릭 ChangeNotifier 기반 프로바이더
class GenericProvider<T> extends ChangeNotifier {
  T _state;
  final T _initialState;

  /// 생성자: 초기 상태를 전달받아 보관합니다.
  GenericProvider(T initialState)
      : _state = initialState,
        _initialState = initialState;

  /// 현재 상태
  T get state => _state;

  /// 상태를 새 값으로 설정하고, 구독자에게 알림을 보냅니다.
  set state(T newState) {
    _state = newState;
    notifyListeners();
  }

  /// 저장된 초기 상태로 상태를 리셋하고, 구독자에게 알림을 보냅니다.
  void clear() {
    _state = _initialState;
    notifyListeners();
  }
}
