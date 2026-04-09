import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/device/chatbot/ChatBotApi.dart';
import 'package:fonend_nhug/api/device/chatbot/chat_request.dart';
import 'package:fonend_nhug/screen/responsive.dart';

class BaoDong extends StatefulWidget {
  const BaoDong({super.key});

  @override
  State<BaoDong> createState() => _BaoDongState();
}

class _BaoDongState extends State<BaoDong> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Danh sách tin nhắn lưu dưới dạng Map
  final List<Map<String, dynamic>> _messages = [
    {
      "text": "Chào sếp! Tớ là Sagari AI. Sếp cần tớ giúp gì cho hệ thống nhà mình không?",
      "isBot": true,
      "time": DateTime.now()
    }
  ];

  bool _isTyping = false;

  // Hàm gửi tin nhắn
  void _sendMessage() async {
    String msg = _controller.text.trim();
    if (msg.isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add({"text": msg, "isBot": false, "time": DateTime.now()});
      _isTyping = true;
    });
    _scrollToBottom();

    // Gọi API
    try {
      final response = await ChatBotApi.sendCommand(ChatRequest(
        macAddress: "F4:65:0B:BF:95:78", // MAC sếp đang dùng
        message: msg,
      ));

      setState(() {
        _messages.add({
          "text": response.botResponse,
          "isBot": true,
          "time": DateTime.now()
        });
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        _messages.add({
          "text": "Lỗi kết nối sếp ơi: $e",
          "isBot": true,
          "time": DateTime.now()
        });
        _isTyping = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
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
                  return _buildChatBubble(m['text'], m['isBot']);
                },
              ),
            ),

            // HIỆU ỨNG BOT ĐANG TRẢ LỜI
            if (_isTyping)
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Sagari đang xử lý...", style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontStyle: FontStyle.italic)),
                ),
              ),

            // 2. THANH NHẬP LIỆU
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  // WIDGET BONG BÓNG TIN NHẮN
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
          style: TextStyle(color: isBot ? Colors.white : Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  // WIDGET THANH GÕ CHỮ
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
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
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