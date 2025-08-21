import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class RtnScreen extends StatefulWidget {
  const RtnScreen({super.key});

  @override
  State<RtnScreen> createState() => _RtnScreenState();
}

class _RtnScreenState extends State<RtnScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(),
      body: Column(children: [Text('test')]),
      bottomNavigationBar: MobileBottomNavigationBar(),
    );
  }
}
