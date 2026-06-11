 import 'package:flutter/material.dart';

class ChatDetailScreen extends StatefulWidget {
  final String contactName;
  final String contactImage;

  const ChatDetailScreen({
    super.key,
    required this.contactName,
    required this.contactImage,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();

  String _formatTime(String timeString) {
    final time = DateTime.parse(timeString);
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'sent':
        return const Icon(Icons.check, size: 14, color: Colors.grey);
      case 'delivered':
        return const Icon(Icons.done_all, size: 14, color: Colors.grey);
      case 'read':
        return const Icon(Icons.done_all, size: 14, color: Colors.blue);
      default:
        return const SizedBox.shrink();
    }
  }

  String _getAutoReply(String userMessage) {
    if (userMessage.contains("سلام") || userMessage.contains("مرحبا")) {
      return "🌹وعليكم السلام ورحمة الله ";
    } else if (userMessage.contains("كيف")) {
      return "الحمد لله، بخير! وأنت؟";
    } else if (userMessage.contains("شكرا")) {
      return "🤍العفو";
    } else if (userMessage.contains("باي") || userMessage.contains("مع السلامة")) {
      return "👋مع السلامة، إلى اللقاء ";
    } else if (userMessage.contains("🙏")) {
      return "🤍🤍";
    } else {
      return "😊تمام";
    }
  }

  void _sendMessage() {
    if (_controller.text.isEmpty) return;

    final userMessage = _controller.text;
    final messageId = DateTime.now().millisecondsSinceEpoch.toString();

    
    setState(() {
      _messages.add({
        'id': messageId,
        'text': userMessage,
        'isMe': true,
        'time': DateTime.now().toString(),
        'status': 'sent',
      });
      _controller.clear();
    });

    
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        final index = _messages.indexWhere((msg) => msg['id'] == messageId);
        if (index != -1) {
          _messages[index]['status'] = 'delivered';
        }
      });
    });

    
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        final index = _messages.indexWhere((msg) => msg['id'] == messageId);
        if (index != -1) {
          _messages[index]['status'] = 'read';
        }
        
        _messages.add({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'text': _getAutoReply(userMessage),
          'isMe': false,
          'time': DateTime.now().toString(),
          'status': 'read',
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage(widget.contactImage),
              child: const Icon(Icons.person, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.contactName,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const Text(
                  "متصل الآن",
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
                      ],
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: AssetImage(widget.contactImage),
                          child: const Icon(Icons.person, size: 50),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          widget.contactName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "ابدأ المحادثة الآن",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    itemCount: _messages.length,
                    itemBuilder: (ctx, index) {
                      final msg = _messages[_messages.length - 1 - index];
                      return Align(
                        alignment: msg['isMe']
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: msg['isMe']
                                ? Colors.green.shade700
                                : Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: msg['isMe']
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg['text'],
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatTime(msg['time']),
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 10),
                                  ),
                                  const SizedBox(width: 4),
                                  if (msg['isMe']) _getStatusIcon(msg['status']),
                                ],
                              ),
                            ],
                          ),
 ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.black,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.grey),
                  onPressed: () {},
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText:'...اكتب رسالة',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey.shade900,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.green),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}