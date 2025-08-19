// lib/screen/mypage/industry/industry_info_edit_screen.dart

import 'package:aetteullo_idst/formatter/formatter.dart';
import 'package:aetteullo_idst/model/address_model.dart';
import 'package:aetteullo_idst/provider/model/user.dart';
import 'package:aetteullo_idst/screen/addr/search_addr_screen.dart';
import 'package:aetteullo_idst/service/common_service.dart';
import 'package:aetteullo_idst/service/user_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IndustryInfoEditScreen extends StatefulWidget {
  final User user;
  const IndustryInfoEditScreen({super.key, required this.user});

  @override
  State<IndustryInfoEditScreen> createState() => _IndustryInfoEditScreenState();
}

class _IndustryInfoEditScreenState extends State<IndustryInfoEditScreen> {
  final TextEditingController _industNmController = TextEditingController();
  final TextEditingController _zipCdController = TextEditingController();
  final TextEditingController _addrController = TextEditingController();
  final TextEditingController _addrDtlController = TextEditingController();
  final TextEditingController _ownerNmController = TextEditingController();
  final TextEditingController _bizKindController = TextEditingController();
  final TextEditingController _bizTypeController = TextEditingController();
  final TextEditingController _bizPhoneController = TextEditingController();
  final TextEditingController _bizEmailController = TextEditingController();
  final TextEditingController _faxController = TextEditingController();

  final UserService _userService = UserService();
  final CommonService _commonService = CommonService();
  final FocusNode _addrDtlFocus = FocusNode();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _industNmController.text = u.industNm;
    _zipCdController.text = u.zipCd;
    _addrController.text = u.addr;
    _addrDtlController.text = u.addrDtl;
    _ownerNmController.text = u.ownerNm;
    _bizKindController.text = u.bizKind;
    _bizTypeController.text = u.bizType;
    _bizPhoneController.text = u.phone;
    _bizEmailController.text = u.email;
    _faxController.text = u.fax;
  }

  @override
  void dispose() {
    _industNmController.dispose();
    _zipCdController.dispose();
    _addrController.dispose();
    _addrDtlController.dispose();
    _ownerNmController.dispose();
    _bizKindController.dispose();
    _bizTypeController.dispose();
    _bizPhoneController.dispose();
    _bizEmailController.dispose();
    _faxController.dispose();
    _addrDtlFocus.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveIndustryInfo() async {
    if (_isSaving) return;

    if (_industNmController.text.trim().isEmpty) {
      _showSnackBar('사업자명을 입력해주세요.');
      return;
    }
    if (_addrController.text.trim().isEmpty) {
      _showSnackBar('주소를 입력해주세요.');
      return;
    }
    if (_ownerNmController.text.trim().isEmpty) {
      _showSnackBar('대표자명을 입력해주세요.');
      return;
    }
    if (_bizKindController.text.trim().isEmpty) {
      _showSnackBar('업종을 입력해주세요.');
      return;
    }
    if (_bizTypeController.text.trim().isEmpty) {
      _showSnackBar('업태를 입력해주세요.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _userService.editIndustry(
        industNm: _industNmController.text,
        zipCd: _zipCdController.text,
        addr: _addrController.text,
        addrDtl: _addrDtlController.text,
        ownerNm: _ownerNmController.text,
        bizPhone: _bizPhoneController.text,
        bizEmail: _bizEmailController.text,
        fax: _faxController.text,
      );

      if (mounted) {
        _commonService.updateAndSetCurrentUser(context);
        Navigator.of(context).pop();
      }

      _showSnackBar('사업장 정보가 성공적으로 저장되었습니다.');
    } catch (e) {
      _showSnackBar('오류가 발생했습니다.\n\$e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _onTapAddr() async {
    final Juso? selected = await Navigator.of(
      context,
    ).push<Juso>(MaterialPageRoute(builder: (_) => const SearchAddrScreen()));
    if (selected != null) {
      setState(() {
        _zipCdController.text = selected.zipNo;
        _addrController.text = selected.roadAddr;
      });
      if (mounted) {
        FocusScope.of(context).requestFocus(_addrDtlFocus);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '사업장 정보 수정',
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
            CustomContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('사업자명'),
                  TextField(
                    controller: _industNmController,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('우편번호'),
                  TextField(
                    controller: _zipCdController,
                    readOnly: true,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('주소'),
                  TextField(
                    controller: _addrController,
                    readOnly: true,
                    decoration: const InputDecoration(isDense: true),
                    onTap: _onTapAddr,
                  ),
                  const SizedBox(height: 16),
                  const Text('상세 주소'),
                  TextField(
                    controller: _addrDtlController,
                    focusNode: _addrDtlFocus,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('대표자명'),
                  TextField(
                    controller: _ownerNmController,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('업종'),
                  TextField(
                    controller: _bizKindController,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('업태'),
                  TextField(
                    controller: _bizTypeController,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('대표번호'),
                  TextField(
                    controller: _bizPhoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('E-MAIL'),
                  TextField(
                    controller: _bizEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(isDense: true),
                  ),
                  const SizedBox(height: 16),
                  const Text('FAX'),
                  TextField(
                    controller: _faxController,
                    decoration: const InputDecoration(isDense: true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveIndustryInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('저장'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 공통 Container 위젯 클래스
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
