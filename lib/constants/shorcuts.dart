import 'package:aetteullo_idst/screen/po/po_list_screen.dart';
import 'package:aetteullo_idst/screen/po/po_screen.dart';
import 'package:flutter/material.dart';

final poShortcuts = [
  {
    'icon': Icons.shopping_cart,
    'label': '발주등록',
    'onTap': (BuildContext cxt) {
      debugPrint('발주관리');
      Navigator.push(cxt, MaterialPageRoute(builder: (_) => const PoScreen()));
    },
    'color': Colors.yellow.shade700,
  },
  {
    'icon': Icons.description,
    'label': '발주내역',
    'onTap': (BuildContext cxt) {
      Navigator.push(
        cxt,
        MaterialPageRoute(builder: (_) => const PoListScreen()),
      );
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송관리',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(
      //     builder: (_) => const ResDeliScreen(),
      //     settings: const RouteSettings(name: 'resDeliList'),
      //   ),
      // );
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.inventory,
    'label': '재고',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(builder: (_) => const StckListScreen()),
      // );
    },
    'color': Colors.purple.shade700,
  },
  {
    'icon': Icons.payment,
    'label': '결제',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(builder: (_) => const StckListScreen()),
      // );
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
      // Navigator.of(
      //   cxt,
      // ).push(MaterialPageRoute(builder: (_) => const SoScreen()));
    },
    'color': Colors.orange.shade700,
  },
  {
    'icon': Icons.gavel,
    'label': '경매',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(
      //     builder: (_) => const AuctionScreen(),
      //     settings: const RouteSettings(name: 'auction'),
      //   ),
      // );
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.exit_to_app,
    'label': '출고요청',
    'onTap': (BuildContext cxt) {
      debugPrint('출고요청 tapped');
      // Navigator.of(
      //   cxt,
      // ).push(MaterialPageRoute(builder: (_) => const OutWhScreen()));
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송요청',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(
      //     builder: (_) => const ReqDeliListScreen(),
      //     settings: const RouteSettings(name: 'deliList'),
      //   ),
      // );
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.inventory,
    'label': '재고',
    'onTap': (BuildContext cxt) {
      // Navigator.push(
      //   cxt,
      //   MaterialPageRoute(builder: (_) => const StckListScreen()),
      // );
    },
    'color': Colors.purple.shade700,
  },
];
