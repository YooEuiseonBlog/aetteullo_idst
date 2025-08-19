import 'package:aetteullo_idst/screen/chat/chat_partner_screen.dart';
import 'package:aetteullo_idst/screen/chat/chat_screen.dart';
import 'package:aetteullo_idst/service/chat_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _chatService = ChatService();
  late Future<List<Map<String, dynamic>>> _chatRooms;
  bool _delFlag = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadChatRooms();
  }

  void _loadChatRooms() {
    setState(() {
      _chatRooms = _chatService.selectChatRoomList();
    });
  }

  void _onPressFloatingButton() async {
    final rst = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ChatPartnerScreen()),
    );

    if (rst != null && rst) {
      _loadChatRooms();
    }
  }

  void _onPressDeleteButton({required int chatRoomId}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      await _chatService.deleteChatRoom(chatRoomId: chatRoomId);

      final original = await _chatRooms;
      final filtered = original
          .where((r) => r['chatRoomId'] != chatRoomId)
          .toList();
      setState(() {
        _chatRooms = Future.value(filtered);
        _delFlag = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('채팅방을 삭제하였습니다.')));
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(
        title: '채팅',
        showChat: false,
        showNotification: !_delFlag,
        showClose: _delFlag,
        onClose: () {
          setState(() {
            _delFlag = false;
          });
        },
      ),
      floatingActionButton: _delFlag
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              onPressed: _onPressFloatingButton,
              child: const Icon(Icons.add, size: 30),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FutureBuilder(
              future: _chatRooms,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // 로딩 중일 때
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  // 에러 났을 때
                  return Center(child: Text('에러 발생: ${snapshot.error}'));
                }

                final chatRoomList = snapshot.data;
                if (chatRoomList == null || chatRoomList.isEmpty) {
                  // 데이터가 비어 있을 때
                  return const Center(child: Text('참여 중인 채팅방이 없습니다.'));
                }
                // 정상적으로 데이터가 있을 때
                return ListView.builder(
                  itemCount: chatRoomList.length,
                  itemBuilder: (context, index) {
                    final chatRoom = chatRoomList[index];
                    final chatRoomId = chatRoom['chatRoomId'] as int;
                    final partnerCd = chatRoom['partnerCd'] as String;
                    final partnerId = chatRoom['partnerUserId'] as int;
                    final partnerUserNm = chatRoom['partnerUserNm'] as String?;
                    return ListTile(
                      leading: const Icon(
                        Icons.chat_bubble_outline_outlined,
                        color: Colors.green,
                      ),
                      trailing: _delFlag
                          ? GestureDetector(
                              onTap: () =>
                                  _onPressDeleteButton(chatRoomId: chatRoomId),
                              child: const Icon(
                                Icons.remove_circle,
                                color: Colors.red,
                              ),
                            )
                          : const Icon(
                              Icons.navigate_next,
                              color: Colors.green,
                            ),
                      titleTextStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      title: Text(chatRoom['partnerNm'] as String? ?? '이름 없음'),
                      subtitle: Text('담당자: $partnerUserNm'),
                      onLongPress: () {
                        debugPrint('test: onLongPress');
                        setState(() {
                          _delFlag = true;
                        });
                      },
                      onTap: _delFlag
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    chatRoomId: chatRoomId,
                                    partnerCd: partnerCd,
                                    partnerId: partnerId,
                                    partnerUserNm: partnerUserNm,
                                  ),
                                ),
                              );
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
