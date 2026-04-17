import 'dart:async';
import 'package:flutter/material.dart';
// 🔥 IMPORT ĐÚNG THEO CẤU TRÚC MỚI CỦA BÁC
import 'package:fonend_nhug/api/device/Api_thietbi.dart';
import 'package:fonend_nhug/api/chtabot/chatbot_model.dart';
import 'package:fonend_nhug/screen/responsive.dart';

class BaoDong extends StatefulWidget {
  const BaoDong({super.key});

  @override
  State<BaoDong> createState() => _BaoDongState();
}

class _BaoDongState extends State<BaoDong> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 🔥 Đã đổi từ List<Map> sang List<ChatMessage> theo model mới
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Chào sếp! Tớ là Sagari AI. Sếp cần tớ giúp gì cho hệ thống nhà mình không?",
      isMe: false,
      time: DateTime.now(),
    )
  ];

  bool _isTyping = false;

  // Hàm gửi tin nhắn
  void _sendMessage() async {
    String msg = _controller.text.trim();
    if (msg.isEmpty) return;

    _controller.clear();
    setState(() {
      // Lưu tin nhắn của người dùng
      _messages.add(ChatMessage(text: msg, isMe: true, time: DateTime.now()));
      _isTyping = true;
    });
    _scrollToBottom();

    // 🔥 GỌI API THEO CLASS API_ThietBI MỚI
    try {
      final response = await API_ThietBI.sendChatCommand(
        "F4:65:0B:BF:95:78", // MAC ESP1 sếp đang dùng
        msg,
      );

      setState(() {
        _messages.add(ChatMessage(
          text: response.botResponse, // Lấy nội dung từ ChatResponse
          isMe: false,
          time: DateTime.now(),
        ));
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: "Lỗi kết nối sếp ơi: $e",
          isMe: false,
          time: DateTime.now(),
        ));
        _isTyping = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    // Giữ nguyên logic cuộn của bác
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
        child: Column(
          children: [
            // 1. DANH SÁCH TIN NHẮN
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final m = _messages[index];
                  // isBot tương đương với !isMe
                  return _buildChatBubble(m.text, !m.isMe);
                },
              ),
            ),

            // HIỆU ỨNG BOT ĐANG TRẢ LỜI
            if (_isTyping)
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Sagari đang xử lý...",
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),

            // 2. THANH NHẬP LIỆU
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  // WIDGET BONG BÓNG TIN NHẮN (GIỮ NGUYÊN DAO DIỆN)
  Widget _buildChatBubble(String text, bool isBot) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isBot ? Colors.white.withOpacity(0.05) : Colors.cyanAccent.withOpacity(0.2),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isBot ? 0 : 20),
            bottomRight: Radius.circular(isBot ? 20 : 0),
          ),
          border: Border.all(color: isBot ? Colors.white12 : Colors.cyanAccent.withOpacity(0.3)),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  // WIDGET THANH GÕ CHỮ (GIỮ NGUYÊN DAO DIỆN)
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: "Nhắn lệnh cho Sagari...",
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: Colors.cyanAccent,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.black),
              onPressed: _sendMessage,
            ),
          )
        ],
      ),
    );
  }
}