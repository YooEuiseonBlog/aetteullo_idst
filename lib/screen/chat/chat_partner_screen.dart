import 'package:aetteullo_idst/service/chat_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ChatPartnerScreen extends StatefulWidget {
  const ChatPartnerScreen({super.key});

  @override
  State<ChatPartnerScreen> createState() => _ChatPartnerScreenState();
}

class _ChatPartnerScreenState extends State<ChatPartnerScreen> {
  final _chatService = ChatService();
  late Future<List<Map<String, dynamic>>> _chatPartners;

  @override
  void initState() {
    super.initState();
    _loadChatPartners();
  }

  void _loadChatPartners() {
    _chatPartners = _chatService.selectChatPartnerList();
  }

  void _onPresseAddButton({
    required String partnerCd,
    required int partnerId,
  }) async {
    final rst = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
        title: const Text('채팅 추가 확인'),
        content: const Text('채팅을 추가하시겠습니까?'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.black87),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('확인'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.grey),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
        ],
      ),
    );

    if (rst != null && rst) {
      await _chatService.insertChatRoom(
        partnerCd: partnerCd,
        partnerId: partnerId,
      );

      if (mounted) {
        Navigator.of(context).pop<bool>(true);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('채팅을 추가하였습니다.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '채팅 추가', showChat: false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FutureBuilder(
              future: _chatPartners,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // 로딩 중일 때
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  // 에러 났을 때
                  return Center(child: Text('에러 발생: ${snapshot.error}'));
                }

                final data = snapshot.data;
                if (data == null || data.isEmpty) {
                  // 데이터가 비어 있을 때
                  return const Center(child: Text('참여 중인 채팅방이 없습니다.'));
                }
                // 정상적으로 데이터가 있을 때
                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final partner = data[index];
                    return ListTile(
                      leading: const Icon(Icons.support_agent),
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.green,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () => _onPresseAddButton(
                          partnerCd: partner['partnerCd'],
                          partnerId: partner['userId'],
                        ),
                        child: const Text('추가'),
                      ),
                      iconColor: Colors.green,
                      titleTextStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      title: Text(partner['partnerNm'] as String? ?? '이름 없음'),
                      subtitle: Text('${partner['userNm']}'),
                      onTap: () {
                        // 채팅 화면으로 이동 등
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
