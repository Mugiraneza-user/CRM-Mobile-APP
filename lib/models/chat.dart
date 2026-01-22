// // lib/models/chat.dart
// class Chat {
//   final String name;
//   final String message;
//   final String date;
//   final String avatarUrl;
//   final bool unread;
//
//   Chat({
//     required this.name,
//     required this.message,
//     required this.date,
//     required this.avatarUrl,
//     this.unread = false,
//   });
// }
// lib/models/chat.dart (Create a new file)
import 'package:customerconnect/models/lead.dart';
import 'package:customerconnect/models/user.dart';

class Chat {
  final int? id;
  final String name;
  final String message;
  final String date;
  final String avatarUrl;
  final bool unread;
  final bool isGroup;
  final int? userId; // For user chats
  final int? leadId; // For lead chats

  Chat({
    this.id,
    required this.name,
    required this.message,
    required this.date,
    required this.avatarUrl,
    this.unread = false,
    this.isGroup = false,
    this.userId,
    this.leadId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'message': message,
      'date': date,
      'avatarUrl': avatarUrl,
      'unread': unread ? 1 : 0,
      'isGroup': isGroup ? 1 : 0,
      if (userId != null) 'userId': userId,
      if (leadId != null) 'leadId': leadId,
    };
  }

  factory Chat.fromMap(Map<String, dynamic> map) {
    return Chat(
      id: map['id'] as int?,
      name: map['name'] as String,
      message: map['message'] as String,
      date: map['date'] as String,
      avatarUrl: map['avatarUrl'] as String,
      unread: (map['unread'] as int?) == 1,
      isGroup: (map['isGroup'] as int?) == 1,
      userId: map['userId'] as int?,
      leadId: map['leadId'] as int?,
    );
  }

  Chat copyWith({
    int? id,
    String? name,
    String? message,
    String? date,
    String? avatarUrl,
    bool? unread,
    bool? isGroup,
    int? userId,
    int? leadId,
  }) {
    return Chat(
      id: id ?? this.id,
      name: name ?? this.name,
      message: message ?? this.message,
      date: date ?? this.date,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      unread: unread ?? this.unread,
      isGroup: isGroup ?? this.isGroup,
      userId: userId ?? this.userId,
      leadId: leadId ?? this.leadId,
    );
  }
}