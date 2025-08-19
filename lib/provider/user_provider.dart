import 'package:aetteullo_idst/provider/model/user.dart';

import 'common/generic_provider.dart';

/// User 모델 전용 Provider
/// GenericProvider<User>를 상속해 로그인 상태와 사용자 정보 관리를 담당합니다.
class UserProvider extends GenericProvider<User> {
  /// 초기 상태: 비로그인 상태로 시작
  UserProvider() : super(User.empty());

  /// 현재 로그인된 사용자 정보
  User get user => state;

  /// 로그인 여부 체크
  bool get isLoggedIn => !state.isEmpty;

  /// 사용자 정보를 업데이트합니다 (로그인/프로필 변경 등)
  void setUser(User newUser) {
    state = newUser;
  }

  /// 사용자 정보를 초기화합니다 (로그아웃)
  void clearUser() {
    clear();
  }
}
