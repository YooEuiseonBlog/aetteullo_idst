class User {
  final int? userId;
  final String loginId;
  final String userNm;
  final String userDiv;
  final String email;
  final String phone;

  // 산업(거래처) 정보
  final String industCd;
  final String industNm; // 추가된 필드
  final String zipCd;
  final String addr;
  final String addrDtl;

  // 사업자 정보
  final String ownerNm;
  final String bizCd;
  final String bizType;
  final String bizKind;

  // 산업 구분(코드+코드명)
  final String industDiv;
  final String industDivNm;

  // 산업 타입(코드+코드명)
  final String industType;
  final String industTypeNm;

  // 사업장 연락처
  final String bizEmail;
  final String bizPhone;
  final String fax;
  final String coNo;

  // 과세 구분(코드+코드명)
  final String taxDiv;
  final String taxDivNm;

  User({
    this.userId,
    required this.loginId,
    required this.userNm,
    required this.userDiv,
    required this.email,
    required this.phone,
    required this.industCd,
    required this.industNm, // 생성자에 포함
    required this.zipCd,
    required this.addr,
    required this.addrDtl,
    required this.ownerNm,
    required this.bizCd,
    required this.bizType,
    required this.bizKind,
    required this.industDiv,
    required this.industDivNm,
    required this.industType,
    required this.industTypeNm,
    required this.bizEmail,
    required this.bizPhone,
    required this.fax,
    required this.coNo,
    required this.taxDiv,
    required this.taxDivNm,
  });

  User.empty()
    : userId = null,
      loginId = '',
      userNm = '',
      userDiv = '',
      email = '',
      phone = '',
      industCd = '',
      industNm = '',
      zipCd = '',
      addr = '',
      addrDtl = '',
      ownerNm = '',
      bizCd = '',
      bizType = '',
      bizKind = '',
      industDiv = '',
      industDivNm = '',
      industType = '',
      industTypeNm = '',
      bizEmail = '',
      bizPhone = '',
      fax = '',
      coNo = '',
      taxDiv = '',
      taxDivNm = '';

  bool get isEmpty => loginId.isEmpty;

  factory User.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    return User(
      userId: (json['userId'] as num?)?.toInt(),
      loginId: s(json['loginId']),
      userNm: s(json['userNm']),
      userDiv: s(json['userDiv']),
      email: s(json['email']),
      phone: s(json['phone']),
      industCd: s(json['industCd']),
      industNm: s(json['industNm']), // fromJson 에서도 매핑
      zipCd: s(json['zipCd']),
      addr: s(json['addr']),
      addrDtl: s(json['addrDtl']),
      ownerNm: s(json['ownerNm']),
      bizCd: s(json['bizCd']),
      bizType: s(json['bizType']),
      bizKind: s(json['bizKind']),
      industDiv: s(json['industDiv']),
      industDivNm: s(json['industDivNm']),
      industType: s(json['industType']),
      industTypeNm: s(json['industTypeNm']),
      bizEmail: s(json['bizEmail']),
      bizPhone: s(json['bizPhone']),
      fax: s(json['fax']),
      coNo: s(json['coNo']),
      taxDiv: s(json['taxDiv']),
      taxDivNm: s(json['taxDivNm']),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'loginId': loginId,
    'userNm': userNm,
    'userDiv': userDiv,
    'email': email,
    'phone': phone,
    'industCd': industCd,
    'industNm': industNm, // toJson 에도 추가
    'zipCd': zipCd,
    'addr': addr,
    'addrDtl': addrDtl,
    'ownerNm': ownerNm,
    'bizCd': bizCd,
    'bizType': bizType,
    'bizKind': bizKind,
    'industDiv': industDiv,
    'industDivNm': industDivNm,
    'industType': industType,
    'industTypeNm': industTypeNm,
    'bizEmail': bizEmail,
    'bizPhone': bizPhone,
    'fax': fax,
    'coNo': coNo,
    'taxDiv': taxDiv,
    'taxDivNm': taxDivNm,
  };
}
