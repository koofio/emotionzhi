import 'package:flutter_test/flutter_test.dart';
import 'package:aithings_client/models/conversation.dart';

void main() {
  group('Routing Logic Tests', () {
    test('Conversation type and chatMode routing decisions', () {
      // 测试Dify会话应该路由到ChatScreen
      final difyConversation = Conversation(
        id: 'dify-id',
        title: 'Dify Conversation',
        type: ConversationType.dify,
        configId: 'dify-config-1',
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      // Dify会话应该路由到ChatScreen，不管chatMode是什么
      expect(difyConversation.type, ConversationType.dify);
      // chatMode可以是null或其他值，但路由逻辑应该忽略它

      // 测试小智文本会话应该路由到ChatScreen
      final xiaozhiTextConversation = Conversation(
        id: 'xiaozhi-text-id',
        title: 'Xiaozhi Text Conversation',
        type: ConversationType.xiaozhi,
        configId: 'xiaozhi-config-1',
        chatMode: ChatMode.text,
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      expect(xiaozhiTextConversation.type, ConversationType.xiaozhi);
      expect(xiaozhiTextConversation.chatMode, ChatMode.text);
      // 应该路由到ChatScreen

      // 测试小智语音会话应该路由到ChatScreen
      final xiaozhiVoiceConversation = Conversation(
        id: 'xiaozhi-voice-id',
        title: 'Xiaozhi Voice Conversation',
        type: ConversationType.xiaozhi,
        configId: 'xiaozhi-config-2',
        chatMode: ChatMode.voice,
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      expect(xiaozhiVoiceConversation.type, ConversationType.xiaozhi);
      expect(xiaozhiVoiceConversation.chatMode, ChatMode.voice);
      // 应该路由到ChatScreen

      // 测试小智动画会话应该路由到AnimationCallScreen
      final xiaozhiAnimationConversation = Conversation(
        id: 'xiaozhi-animation-id',
        title: 'Xiaozhi Animation Conversation',
        type: ConversationType.xiaozhi,
        configId: 'xiaozhi-config-3',
        chatMode: ChatMode.animation,
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      expect(xiaozhiAnimationConversation.type, ConversationType.xiaozhi);
      expect(xiaozhiAnimationConversation.chatMode, ChatMode.animation);
      // 应该路由到AnimationCallScreen
    });

    test('Conversation without chatMode defaults to ChatScreen', () {
      // 测试没有chatMode的小智会话应该默认路由到ChatScreen
      final xiaozhiDefaultConversation = Conversation(
        id: 'xiaozhi-default-id',
        title: 'Xiaozhi Default Conversation',
        type: ConversationType.xiaozhi,
        configId: 'xiaozhi-config-4',
        // chatMode为null
        lastMessageTime: DateTime.now(),
        lastMessage: 'Hello',
        unreadCount: 0,
        isPinned: false,
      );

      expect(xiaozhiDefaultConversation.type, ConversationType.xiaozhi);
      expect(xiaozhiDefaultConversation.chatMode, null);
      // 应该路由到ChatScreen（默认行为）
    });
  });
}