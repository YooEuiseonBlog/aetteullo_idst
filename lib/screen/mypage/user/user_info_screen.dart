import 'package:aetteullo_idst/provider/model/user.dart';
import 'package:aetteullo_idst/screen/mypage/user/user_info_edit_screen.dart';
import 'package:aetteullo_idst/service/common_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class UserInfoScreen extends StatelessWidget {
  const UserInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider에서 전역 사용자 데이터를 가져옵니다.
    final User user = CommonService().getCurrentUser(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '사용자 정보',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        showSearch: false,
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 사용자 정보 표시 영역
            CustomContainer(
              child: Column(
                children: [
                  InfoField(
                    label: "아이디",
                    value: user.loginId,
                    fontWeight: FontWeight.bold,
                    removeUnderline: true,
                  ),
                  const SizedBox(height: 8),
                  InfoField(
                    label: "사용자명",
                    value: user.userNm,
                    fontWeight: FontWeight.bold,
                    removeUnderline: true,
                  ),
                  const SizedBox(height: 8),
                  InfoField(
                    label: "연락처",
                    value: user.phone,
                    fontWeight: FontWeight.bold,
                    removeUnderline: true,
                  ),
                  const SizedBox(height: 8),
                  InfoField(
                    label: "E-Mail",
                    value: user.email,
                    fontWeight: FontWeight.bold,
                    removeUnderline: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // '정보 수정' 버튼
            Container(
              width: double.infinity,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UserInfoEditScreen(user: user),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: const Text('정보 수정'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 공통 Container 위젯 클래스 (padding, border, borderRadius 적용)
class CustomContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const CustomContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

/// 주문 정보 필드 위젯 클래스 (라벨과 값을 좌우로 배치)
class InfoField extends StatelessWidget {
  final String label;
  final String value;
  final bool removeUnderline;
  final FontWeight? fontWeight;

  const InfoField({
    super.key,
    required this.label,
    required this.value,
    this.removeUnderline = false,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: removeUnderline
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade300, width: 1.0),
              ),
              color: Colors.white,
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start, // 세로 방향 정렬
        children: [
          // 라벨
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          ),
          const SizedBox(width: 8),
          // 값
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right, // 오른쪽 정렬
              style: TextStyle(
                fontSize: 16,
                fontWeight: fontWeight ?? FontWeight.normal,
              ),
              // 여러 줄로 표시
              softWrap: true,
              maxLines: 3, // 필요 시 더 늘릴 수 있음
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
