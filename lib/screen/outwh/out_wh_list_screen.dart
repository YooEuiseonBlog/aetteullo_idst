import 'package:aetteullo_idst/service/out_wh_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class OutWhListScreen extends StatefulWidget {
  const OutWhListScreen({super.key});

  @override
  State<OutWhListScreen> createState() => _OutWhListScreenState();
}

class _OutWhListScreenState extends State<OutWhListScreen> {
  final OutWhService _outWhService = OutWhService();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(title: '출고요청'),
      body: Column(children: [Text('fest')]),
      bottomNavigationBar: MobileBottomNavigationBar(),
    );
  }
}
