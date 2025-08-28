import 'package:flutter/material.dart';

final poShortcuts = [
  {
    'icon': Icons.shopping_cart,
    'label': '발주등록',
    'onTap': (BuildContext cxt) {
      debugPrint('수주관리 tapped');
      Navigator.pushNamed(cxt, '/po');
    },
    'color': Colors.yellow.shade700,
  },
  {
    'icon': Icons.description,
    'label': '발주내역',
    'onTap': (BuildContext cxt) {
      debugPrint('수주관리 tapped');
      Navigator.pushNamed(cxt, '/poList');
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송관리',
    'onTap': (BuildContext cxt) {
      debugPrint('수주관리 tapped');
      Navigator.pushNamed(cxt, '/deli/res');
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.payment,
    'label': '결제관리',
    'onTap': (BuildContext cxt) {
      debugPrint('결제관리 tapped');
      Navigator.pushNamed(cxt, '/payment');
    },
    'color': Colors.orange.shade700,
  },
];

final soShortcuts = [
  {
    'icon': Icons.description,
    'label': '수주관리',
    'onTap': (BuildContext cxt) {
      debugPrint('수주관리 tapped');
      Navigator.pushNamed(cxt, '/so');
    },
    'color': Colors.orange.shade700,
  },
  // {
  //   'icon': Icons.gavel,
  //   'label': '경매',
  //   'onTap': (BuildContext cxt) {
  //     debugPrint('경매 tapped');
  //     Navigator.pushNamed(cxt, '/auction');
  //   },
  //   'color': Colors.green.shade700,
  // },
  {
    'icon': Icons.exit_to_app,
    'label': '출고요청',
    'onTap': (BuildContext cxt) {
      debugPrint('출고요청 tapped');
      Navigator.pushNamed(cxt, '/outwh');
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송요청',
    'onTap': (BuildContext cxt) {
      debugPrint('배송요청 tapped');
      Navigator.pushNamed(cxt, '/deli/req');
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.inventory,
    'label': '재고',
    'onTap': (BuildContext cxt) {
      debugPrint('재고 tapped');
      Navigator.pushNamed(cxt, '/stck');
    },
    'color': Colors.purple.shade700,
  },
];
