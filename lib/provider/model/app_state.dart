// lib/model/app_state.dart

class AppState {
  final int basketCount;
  final int notificationCount;
  final int navIndex;
  final Categories ctgry;

  /// 코드 테이블: 코드명 → ComCode 리스트
  final Map<String, List<ComCode>> comCodes;

  /// 배송업체(raw Map) 리스트
  final List<Map<String, dynamic>> deliComList;

  const AppState({
    this.basketCount = 0,
    this.notificationCount = 0,
    this.navIndex = 0,
    this.ctgry = const Categories(),
    this.comCodes = const {},
    this.deliComList = const [],
  });

  AppState copyWith({
    int? basketCount,
    int? notificationCount,
    int? navIndex,
    Categories? ctgry,
    Map<String, List<ComCode>>? comCodes,
    List<Map<String, dynamic>>? deliComList,
  }) {
    return AppState(
      basketCount: basketCount ?? this.basketCount,
      notificationCount: notificationCount ?? this.notificationCount,
      navIndex: navIndex ?? this.navIndex,
      ctgry: ctgry ?? this.ctgry,
      comCodes: comCodes ?? this.comCodes,
      deliComList: deliComList ?? this.deliComList,
    );
  }
}

class Categories {
  final List<String> mainCtgry;
  final List<String> midCtgry;
  final List<String> subCtgry;

  const Categories({
    this.mainCtgry = const [],
    this.midCtgry = const [],
    this.subCtgry = const [],
  });

  Categories copyWith({
    List<String>? mainCtgry,
    List<String>? midCtgry,
    List<String>? subCtgry,
  }) {
    return Categories(
      mainCtgry: mainCtgry ?? this.mainCtgry,
      midCtgry: midCtgry ?? this.midCtgry,
      subCtgry: subCtgry ?? this.subCtgry,
    );
  }

  factory Categories.fromJson(Map<String, dynamic> json) {
    // 백엔드가 List<Map> 형태로 내려주면 적절히 변환
    final main = (json['mainCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    final mid = (json['midCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    final sub = (json['subCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    return Categories(mainCtgry: main, midCtgry: mid, subCtgry: sub);
  }

  Map<String, dynamic> toJson() => {
        'mainCtgry': mainCtgry,
        'midCtgry': midCtgry,
        'subCtgry': subCtgry,
      };
}

class ComCode {
  final String key;
  final String name;

  const ComCode({
    required this.key,
    required this.name,
  });

  factory ComCode.fromJson(Map<String, dynamic> json) {
    return ComCode(
      key: json['key'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'name': name,
      };
}
