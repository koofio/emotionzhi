enum ConversationType { dify, xiaozhi }

/// 聊天模式枚举
enum ChatMode {
  text,        // 文本模式
  voice,       // 语音模式
  animation    // 动画聊天模式
}

class Conversation {
  final String id;
  final String title;
  final ConversationType type;
  final String
  configId; // For both Xiaozhi and Dify conversations, references the config
  final ChatMode? chatMode; // 聊天模式，用于区分不同的交互方式
  final DateTime lastMessageTime;
  final String lastMessage;
  final int unreadCount;
  final bool isPinned;

  Conversation({
    required this.id,
    required this.title,
    required this.type,
    this.configId = '',
    this.chatMode,
    required this.lastMessageTime,
    required this.lastMessage,
    this.unreadCount = 0,
    this.isPinned = false,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    ChatMode? chatMode;
    if (json['chatMode'] != null) {
      try {
        chatMode = ChatMode.values.byName(json['chatMode']);
      } catch (e) {
        chatMode = null; // 向后兼容，如果解析失败则为null
      }
    }
    
    return Conversation(
      id: json['id'],
      title: json['title'],
      type: ConversationType.values.byName(json['type']),
      configId: json['configId'] ?? '',
      chatMode: chatMode,
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
      lastMessage: json['lastMessage'],
      unreadCount: json['unreadCount'] ?? 0,
      isPinned: json['isPinned'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'configId': configId,
      'chatMode': chatMode?.name,
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'lastMessage': lastMessage,
      'unreadCount': unreadCount,
      'isPinned': isPinned,
    };
  }

  Conversation copyWith({
    String? title,
    ConversationType? type,
    String? configId,
    ChatMode? chatMode,
    DateTime? lastMessageTime,
    String? lastMessage,
    int? unreadCount,
    bool? isPinned,
  }) {
    return Conversation(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      configId: configId ?? this.configId,
      chatMode: chatMode ?? this.chatMode,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}
