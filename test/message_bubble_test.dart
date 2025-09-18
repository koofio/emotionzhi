import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:aithings_client/widgets/message_bubble.dart';
import 'package:aithings_client/models/message.dart';
import 'package:aithings_client/models/conversation.dart';
import 'package:aithings_client/providers/conversation_provider.dart';

void main() {
  group('MessageBubble Tests', () {
    late Message testMessage;

    setUp(() {
      testMessage = Message(
        id: 'test-message-id',
        conversationId: 'test-conversation-id',
        role: MessageRole.user,
        content: 'Hello, this is a test message',
        timestamp: DateTime.now(),
      );
    });

    testWidgets('renders user message correctly', (WidgetTester tester) async {
      final conversationProvider = ConversationProvider();

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ConversationProvider>.value(
            value: conversationProvider,
            child: Scaffold(
              body: MessageBubble(
                message: testMessage,
              ),
            ),
          ),
        ),
      );

      // Verify the message content is displayed
      expect(find.text('Hello, this is a test message'), findsOneWidget);

      // Verify it uses Card widget (Material 3 component)
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('renders assistant message with correct styling', (WidgetTester tester) async {
      // Create an assistant message
      final assistantMessage = Message(
        id: 'assistant-message-id',
        conversationId: 'test-conversation-id',
        role: MessageRole.assistant,
        content: 'This is an assistant response',
        timestamp: DateTime.now(),
      );

      final conversationProvider = ConversationProvider();

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ConversationProvider>.value(
            value: conversationProvider,
            child: Scaffold(
              body: MessageBubble(
                message: assistantMessage,
              ),
            ),
          ),
        ),
      );

      // Verify the message content is displayed
      expect(find.text('This is an assistant response'), findsOneWidget);

      // Verify it uses Card widget (Material 3 component)
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('displays timestamp correctly', (WidgetTester tester) async {
      final conversationProvider = ConversationProvider();

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ConversationProvider>.value(
            value: conversationProvider,
            child: Scaffold(
              body: MessageBubble(
                message: testMessage,
              ),
            ),
          ),
        ),
      );

      // Format the expected timestamp
      final formattedTime = DateFormat('HH:mm').format(testMessage.timestamp!);

      // Verify the timestamp is displayed
      expect(find.text(formattedTime), findsOneWidget);
    });

    testWidgets('handles system messages correctly', (WidgetTester tester) async {
      // Create a system message
      final systemMessage = Message(
        id: 'system-message-id',
        conversationId: 'test-conversation-id',
        role: MessageRole.system,
        content: 'System notification message',
        timestamp: DateTime.now(),
      );

      final conversationProvider = ConversationProvider();

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ConversationProvider>.value(
            value: conversationProvider,
            child: Scaffold(
              body: MessageBubble(
                message: systemMessage,
              ),
            ),
          ),
        ),
      );

      // Verify the system message content is displayed
      expect(find.text('System notification message'), findsOneWidget);

      // Verify it uses Card widget (Material 3 component)
      expect(find.byType(Card), findsOneWidget);
    });
  });
}