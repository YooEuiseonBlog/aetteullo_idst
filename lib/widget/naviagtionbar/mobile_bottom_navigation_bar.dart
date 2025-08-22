import 'package:aetteullo_idst/service/common_service.dart';
import 'package:flutter/material.dart';

class MobileBottomNavigationBar extends StatelessWidget {
  const MobileBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final service = CommonService();
    final currentIndex = service.getNavIndex(context);

    return BottomNavigationBar(
      backgroundColor: Colors.white,
      currentIndex: currentIndex,
      onTap: (index) {
        // 인덱스가 같으면 아무 동작도 수행하지 않음
        if (index == currentIndex) return;

        // 다른 인덱스면 Provider에 저장
        service.setNavIndex(context, index);

        // 화면 전환
        switch (index) {
          case 0:
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            );
            break;
          case 1:
            Navigator.pushNamed(context, "/po");
            break;
          case 2:
            Navigator.pushNamed(context, "/so");
            break;
          case 3:
            Navigator.pushNamed(context, "/deli/req");
            break;
          case 4:
            Navigator.pushNamed(context, "/deli/res");
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: '홈',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add_shopping_cart_outlined),
          activeIcon: Icon(Icons.add_shopping_cart),
          label: '발주등록',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_outlined),
          activeIcon: Icon(Icons.list),
          label: '수주관리',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_mall_outlined),
          activeIcon: Icon(Icons.local_mall),
          label: '배송요청',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_shipping_outlined),
          activeIcon: Icon(Icons.local_shipping),
          label: '배송관리',
        ),
      ],
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF0CC377),
      unselectedItemColor: Colors.grey,
    );
  }
}
