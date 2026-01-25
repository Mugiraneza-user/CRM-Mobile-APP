// chart_tile.dart
import 'package:flutter/material.dart';
import '../../models/chat.dart';
import 'message_screen.dart'; // import Chat model

class ChatTile extends StatelessWidget {
  final Chat chat;

  const ChatTile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(chat.avatarUrl),
      ),
      title: Text(chat.name),
      subtitle: Text(chat.message),
      trailing: Text(chat.date),
    );
  }
}
