import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aithings_client/models/animation_config.dart';
import 'package:aithings_client/cubits/face_animation_cubit.dart';
import 'package:aithings_client/cubits/face_animation_state.dart';
import 'package:aithings_client/widgets/animation/robot_face_widget.dart';

/// 动画功能测试
void main() {
  group('Animation Config Tests', () {
    test('FaceExpression fromAIResponse should return correct expression', () {
      // 测试开心表情识别
      expect(
        FaceExpressionExtension.fromAIResponse('我很开心'),
        equals(FaceExpression.happy),
      );
      
      // 测试惊讶表情识别
      expect(
        FaceExpressionExtension.fromAIResponse('哇，这太震惊了'),
        equals(FaceExpression.surprised),
      );
      
      // 测试困惑表情识别
      expect(
        FaceExpressionExtension.fromAIResponse('我不明白这是什么意思'),
        equals(FaceExpression.confused),
      );
      
      // 测试默认表情
      expect(
        FaceExpressionExtension.fromAIResponse('普通的回复'),
        equals(FaceExpression.neutral),
      );
    });

    test('AnimationConfig should have correct default values', () {
      const config = AnimationConfig();
      
      expect(config.expression, equals(FaceExpression.neutral));
      expect(config.eyeColor, equals(Colors.cyan));
      expect(config.mouthColor, equals(Colors.pink));
      expect(config.isBlinking, equals(false));
      expect(config.isSpeaking, equals(false));
      expect(config.animationSpeed, equals(1.0));
      expect(config.autoBlinkEnabled, equals(true));
      expect(config.faceSize, equals(FaceSize.medium));
    });

    test('FaceSize scaleFactor should return correct values', () {
      expect(FaceSize.small.scaleFactor, equals(0.8));
      expect(FaceSize.medium.scaleFactor, equals(2.0));
      expect(FaceSize.large.scaleFactor, equals(3.2));
    });
  });

  group('FaceAnimationCubit Tests', () {
    late FaceAnimationCubit cubit;

    setUp(() {
      cubit = FaceAnimationCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state should be correct', () {
      expect(cubit.state.config.expression, equals(FaceExpression.neutral));
      expect(cubit.state.isBlinking, equals(false));
      expect(cubit.state.isSpeaking, equals(false));
      expect(cubit.state.isPressed, equals(false));
      expect(cubit.state.showControls, equals(true));
      expect(cubit.state.isConnected, equals(false));
    });

    test('updateExpression should change expression', () {
      cubit.updateExpression(FaceExpression.happy);
      expect(cubit.state.config.expression, equals(FaceExpression.happy));
    });

    test('updateExpressionFromAIResponse should analyze content and set expression', () {
      cubit.updateExpressionFromAIResponse('我非常开心！');
      expect(cubit.state.config.expression, equals(FaceExpression.happy));
    });

    test('updateEyeColor should change eye color', () {
      cubit.updateEyeColor(Colors.red);
      expect(cubit.state.config.eyeColor, equals(Colors.red));
    });

    test('updateMouthColor should change mouth color', () {
      cubit.updateMouthColor(Colors.green);
      expect(cubit.state.config.mouthColor, equals(Colors.green));
    });

    test('updateFaceSize should change face size', () {
      cubit.updateFaceSize(FaceSize.large);
      expect(cubit.state.config.faceSize, equals(FaceSize.large));
    });

    test('triggerBlink should set blinking state', () async {
      cubit.triggerBlink();
      expect(cubit.state.isBlinking, equals(true));
      
      // Wait for blink to complete
      await Future.delayed(const Duration(milliseconds: 200));
      expect(cubit.state.isBlinking, equals(false));
    });

    test('startSpeaking should set speaking state', () {
      cubit.startSpeaking();
      expect(cubit.state.isSpeaking, equals(true));
      expect(cubit.state.config.expression, equals(FaceExpression.speaking));
    });

    test('stopSpeaking should reset speaking state', () {
      cubit.startSpeaking();
      cubit.stopSpeaking();
      expect(cubit.state.isSpeaking, equals(false));
      expect(cubit.state.config.expression, equals(FaceExpression.neutral));
    });

    test('onFaceTap should set pressed state and cycle expression', () async {
      final initialExpression = cubit.state.config.expression;
      cubit.onFaceTap();
      
      expect(cubit.state.isPressed, equals(true));
      expect(cubit.state.config.expression, isNot(equals(initialExpression)));
      
      // Wait for pressed state to reset
      await Future.delayed(const Duration(milliseconds: 150));
      expect(cubit.state.isPressed, equals(false));
    });

    test('updateConnectionStatus should update connection state', () {
      cubit.updateConnectionStatus(true, '测试连接成功');
      expect(cubit.state.isConnected, equals(true));
      expect(cubit.state.statusMessage, equals('测试连接成功'));
    });

    test('toggleControls should toggle controls visibility', () {
      final initialShowControls = cubit.state.showControls;
      cubit.toggleControls();
      expect(cubit.state.showControls, equals(!initialShowControls));
    });

    test('toggleAutoBlinking should toggle auto blink setting', () {
      final initialAutoBlinkEnabled = cubit.state.config.autoBlinkEnabled;
      cubit.toggleAutoBlinking();
      expect(cubit.state.config.autoBlinkEnabled, equals(!initialAutoBlinkEnabled));
    });

    test('reset should restore default state', () {
      // Change state
      cubit.updateExpression(FaceExpression.happy);
      cubit.updateEyeColor(Colors.red);
      cubit.startSpeaking();
      
      // Reset
      cubit.reset();
      
      expect(cubit.state.config.expression, equals(FaceExpression.neutral));
      expect(cubit.state.config.eyeColor, equals(Colors.cyan));
      expect(cubit.state.isSpeaking, equals(false));
    });
  });

  group('RobotFaceWidget Tests', () {
    testWidgets('RobotFaceWidget should build correctly', (WidgetTester tester) async {
      final cubit = FaceAnimationCubit();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const RobotFaceWidget(),
            ),
          ),
        ),
      );

      expect(find.byType(RobotFaceWidget), findsOneWidget);
      
      cubit.close();
    });

    testWidgets('RobotFaceWidget should respond to tap when enabled', (WidgetTester tester) async {
      final cubit = FaceAnimationCubit();
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: RobotFaceWidget(
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(RobotFaceWidget));
      await tester.pump();
      
      expect(tapped, equals(true));
      
      // 等待所有定时器完成
      await tester.pumpAndSettle();
      cubit.close();
    });

    testWidgets('RobotFaceWidget should not respond to tap when disabled', (WidgetTester tester) async {
      final cubit = FaceAnimationCubit();
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: RobotFaceWidget(
                enableTap: false,
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(RobotFaceWidget));
      await tester.pump();
      
      expect(tapped, equals(false));
      
      // 等待所有定时器完成
      await tester.pumpAndSettle();
      cubit.close();
    });
  });

  group('Integration Tests', () {
    testWidgets('Face animation should update based on AI response', (WidgetTester tester) async {
      final cubit = FaceAnimationCubit();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const RobotFaceWidget(),
            ),
          ),
        ),
      );

      // Test happy response
      cubit.updateExpressionFromAIResponse('我很开心今天遇到你！');
      await tester.pump();
      expect(cubit.state.config.expression, equals(FaceExpression.happy));

      // Test surprised response
      cubit.updateExpressionFromAIResponse('哇！这真是太令人震惊了！');
      await tester.pump();
      expect(cubit.state.config.expression, equals(FaceExpression.surprised));

      // Test love response
      cubit.updateExpressionFromAIResponse('我爱这个功能！');
      await tester.pump();
      expect(cubit.state.config.expression, equals(FaceExpression.love));
      
      cubit.close();
    });

    testWidgets('Speaking animation should work correctly', (WidgetTester tester) async {
      final cubit = FaceAnimationCubit();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const RobotFaceWidget(),
            ),
          ),
        ),
      );

      // Start speaking
      cubit.startSpeaking();
      await tester.pump();
      expect(cubit.state.isSpeaking, equals(true));
      expect(cubit.state.config.expression, equals(FaceExpression.speaking));

      // Stop speaking
      cubit.stopSpeaking();
      await tester.pump();
      expect(cubit.state.isSpeaking, equals(false));
      expect(cubit.state.config.expression, equals(FaceExpression.neutral));
      
      cubit.close();
    });
  });
}