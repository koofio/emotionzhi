import 'package:flutter_test/flutter_test.dart';
import 'package:aithings_client/models/conversation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Conversation Persistence Tests', () {
    late Conversation conversationWithChatMode;
    late Conversation conversationWithoutChatMode;

    setUp(() {
      // 创建带chatMode的会话
      conversationWithChatMode = Conversation(
        id: 'test-id-1',
        title: 'Test Conversation with ChatMode',
        type: ConversationType.xiaozhi,
        configId: 'config-1',
        chatMode: ChatMode.animation,
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      // 创建不带chatMode的会话（模拟旧数据）
      conversationWithoutChatMode = Conversation(
        id: 'test-id-2',
        title: 'Test Conversation without ChatMode',
        type: ConversationType.dify,
        configId: 'config-2',
        // chatMode 为 null
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hi',
        unreadCount: 0,
        isPinned: false,
      );
    });

    test('Conversation toJson and fromJson with chatMode', () {
      // 测试序列化
      final json = conversationWithChatMode.toJson();
      expect(json['chatMode'], 'animation');

      // 测试反序列化
      final restored = Conversation.fromJson(json);
      expect(restored.chatMode, ChatMode.animation);
      expect(restored.id, conversationWithChatMode.id);
      expect(restored.title, conversationWithChatMode.title);
    });

    test('Conversation toJson and fromJson without chatMode', () {
      // 测试序列化
      final json = conversationWithoutChatMode.toJson();
      expect(json['chatMode'], null);

      // 测试反序列化
      final restored = Conversation.fromJson(json);
      expect(restored.chatMode, null);
      expect(restored.id, conversationWithoutChatMode.id);
      expect(restored.title, conversationWithoutChatMode.title);
    });

    test('Conversation fromJson with invalid chatMode handles gracefully', () {
      // 创建包含无效chatMode的JSON数据
      final invalidJson = {
        'id': 'test-id-3',
        'title': 'Test with invalid chatMode',
        'type': 'xiaozhi',
        'configId': 'config-3',
        'chatMode': 'invalid_mode', // 不存在的模式
        'lastMessageTime': DateTime.now().toIso8601String(),
        'lastMessage': 'Test',
        'unreadCount': 0,
        'isPinned': false,
      };

      // 应该优雅地处理无效值，chatMode为null
      final restored = Conversation.fromJson(invalidJson);
      expect(restored.chatMode, null);
      expect(restored.id, 'test-id-3');
      expect(restored.title, 'Test with invalid chatMode');
    });
  });
}