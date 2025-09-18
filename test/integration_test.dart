import 'package:flutter_test/flutter_test.dart';
import 'package:aithings_client/models/conversation.dart';
import 'package:aithings_client/providers/conversation_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Integration Tests', () {
    late ConversationProvider conversationProvider;

    setUp(() async {
      // 清除之前的测试数据
      SharedPreferences.setMockInitialValues({});
      conversationProvider = ConversationProvider();
      // 等待初始化完成
      await Future.delayed(Duration(milliseconds: 100));
    });

    test('Create conversation with chatMode and persist', () async {
      // 创建带chatMode的会话
      final conversation = await conversationProvider.createConversation(
        title: 'Test Animation Conversation',
        type: ConversationType.xiaozhi,
        configId: 'test-config-id',
        chatMode: ChatMode.animation,
      );

      // 验证会话已创建
      expect(conversation.title, 'Test Animation Conversation');
      expect(conversation.type, ConversationType.xiaozhi);
      expect(conversation.chatMode, ChatMode.animation);
      expect(conversation.configId, 'test-config-id');

      // 验证会话已添加到提供者中
      expect(conversationProvider.conversations.length, 1);
      expect(conversationProvider.conversations.first.id, conversation.id);

      // 重新加载提供者以测试持久化
      conversationProvider = ConversationProvider();
      await Future.delayed(Duration(milliseconds: 100));

      // 验证会话已正确持久化和恢复
      expect(conversationProvider.conversations.length, 1);
      final restoredConversation = conversationProvider.conversations.first;
      expect(restoredConversation.id, conversation.id);
      expect(restoredConversation.title, 'Test Animation Conversation');
      expect(restoredConversation.type, ConversationType.xiaozhi);
      expect(restoredConversation.chatMode, ChatMode.animation);
      expect(restoredConversation.configId, 'test-config-id');
    });

    test('Create conversation without chatMode and persist', () async {
      // 创建不带chatMode的会话（模拟旧数据）
      final conversation = await conversationProvider.createConversation(
        title: 'Test Default Conversation',
        type: ConversationType.dify,
        configId: 'dify-config-id',
        // 不设置chatMode
      );

      // 验证会话已创建
      expect(conversation.title, 'Test Default Conversation');
      expect(conversation.type, ConversationType.dify);
      expect(conversation.chatMode, null);
      expect(conversation.configId, 'dify-config-id');

      // 验证会话已添加到提供者中
      expect(conversationProvider.conversations.length, 1);
      expect(conversationProvider.conversations.first.id, conversation.id);

      // 重新加载提供者以测试持久化
      conversationProvider = ConversationProvider();
      await Future.delayed(Duration(milliseconds: 100));

      // 验证会话已正确持久化和恢复
      expect(conversationProvider.conversations.length, 1);
      final restoredConversation = conversationProvider.conversations.first;
      expect(restoredConversation.id, conversation.id);
      expect(restoredConversation.title, 'Test Default Conversation');
      expect(restoredConversation.type, ConversationType.dify);
      expect(restoredConversation.chatMode, null);
      expect(restoredConversation.configId, 'dify-config-id');
    });
  });
}