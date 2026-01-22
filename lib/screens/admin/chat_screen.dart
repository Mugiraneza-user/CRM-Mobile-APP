import 'package:flutter/material.dart';
import '/models/chat.dart';

// Message model
class Message {
  final String text;
  final bool isMe;
  final String time;

  Message({
    required this.text,
    required this.isMe,
    required this.time,
  });
}

void main() {
  runApp(
    chatWith(
      chat: Chat(
        name: "Smith Mathew",
        message: "Hi, David. Hope you're doing well...",
        date: "29 Mar",
        avatarUrl: "https://placehold.co/50x50",
        unread: true,
      ),
    ),
  );
}

class chatWith extends StatelessWidget {
  final Chat chat;

  const chatWith({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Chat App",
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF12202F),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF192837),
          elevation: 0,
        ),
      ),
      home: ChatScreen(chat: chat),
    );
  }
}

class ChatScreen extends StatelessWidget {
  final Chat chat;

  const ChatScreen({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final List<Message> messages = [
      Message(text: "Are you still travelling?", isMe: false, time: "3:00 PM"),
      Message(text: "Yes, I'm at Istanbul.", isMe: true, time: "3:01 PM"),
      Message(text: "OoOo, That's so Cool!", isMe: false, time: "3:02 PM"),
      Message(text: "Raining??", isMe: false, time: "3:02 PM"),
      Message(text: "Ok!", isMe: true, time: "3:05 PM"),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _buildChatArea(messages)),
                  _buildStatsPanel(),
                ],
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFF192837),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(chat.avatarUrl),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chat.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(
                    "Active Now",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  )
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  // CHAT MESSAGES AREA
  Widget _buildChatArea(List<Message> messages) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final msg = messages[index];

          return Align(
            alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: msg.isMe
                    ? Colors.blueAccent.withOpacity(0.7)
                    : const Color(0xFF243544),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft:
                  msg.isMe ? const Radius.circular(18) : Radius.zero,
                  bottomRight:
                  msg.isMe ? Radius.zero : const Radius.circular(18),
                ),
              ),
              constraints: const BoxConstraints(maxWidth: 260),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    msg.text,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    msg.time,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // INPUT BAR
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: const Color(0xFF192837),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF243544),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: const [
                  Expanded(
                    child: TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Icon(Icons.send, color: Colors.blueAccent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // STATS PANEL
  Widget _buildStatsPanel() {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF101A25),
      child: Column(
        children: [
          const Text(
            "Stats",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 70,
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                "Chart",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text("Messages Sent: 120",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          const Text("Active: 5h Today",
              style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
