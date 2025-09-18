import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aithings_client/models/animation_config.dart';
import 'package:aithings_client/cubits/face_animation_cubit.dart';
import 'package:aithings_client/widgets/animation/robot_face_widget.dart';

/// 面部表情完整测试
void main() {
  group('Face Expression Tests', () {
    late FaceAnimationCubit cubit;

    setUp(() {
      cubit = FaceAnimationCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('All FaceExpressions should be supported', () {
      // 测试所有面部表情都能正确设置
      for (final expression in FaceExpression.values) {
        cubit.updateExpression(expression);
        expect(cubit.state.config.expression, equals(expression));
      }
    });

    testWidgets('All FaceExpressions should render correctly', (WidgetTester tester) async {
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

      // 测试所有面部表情都能正确渲染
      for (final expression in FaceExpression.values) {
        cubit.updateExpression(expression);
        await tester.pump();
        expect(cubit.state.config.expression, equals(expression));
      }
    });
  });

  group('Advanced Animation Tests', () {
    late FaceAnimationCubit cubit;

    setUp(() {
      cubit = FaceAnimationCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('Blinking animation should work correctly', () async {
      // 测试手动眨眼
      expect(cubit.state.isBlinking, equals(false));
      cubit.triggerBlink();
      expect(cubit.state.isBlinking, equals(true));
      
      // 等待眨眼完成
      await Future.delayed(const Duration(milliseconds: 200));
      expect(cubit.state.isBlinking, equals(false));
    });

    test('Auto-blinking should work correctly', () async {
      // 默认情况下自动眨眼是启用的
      expect(cubit.state.config.autoBlinkEnabled, equals(true));
      
      // 禁用自动眨眼
      cubit.toggleAutoBlinking();
      expect(cubit.state.config.autoBlinkEnabled, equals(false));
      
      // 重新启用自动眨眼
      cubit.toggleAutoBlinking();
      expect(cubit.state.config.autoBlinkEnabled, equals(true));
    });

    test('Speaking animation should work correctly', () {
      // 测试开始说话
      cubit.startSpeaking();
      expect(cubit.state.isSpeaking, equals(true));
      expect(cubit.state.config.expression, equals(FaceExpression.speaking));
      
      // 测试停止说话
      cubit.stopSpeaking();
      expect(cubit.state.isSpeaking, equals(false));
      expect(cubit.state.config.expression, equals(FaceExpression.neutral));
    });

    test('Face size should be configurable', () {
      // 测试所有尺寸选项
      for (final size in FaceSize.values) {
        cubit.updateFaceSize(size);
        expect(cubit.state.config.faceSize, equals(size));
      }
    });

    test('Colors should be configurable', () {
      // 测试眼部颜色
      cubit.updateEyeColor(Colors.red);
      expect(cubit.state.config.eyeColor, equals(Colors.red));
      
      // 测试嘴部颜色
      cubit.updateMouthColor(Colors.blue);
      expect(cubit.state.config.mouthColor, equals(Colors.blue));
    });
  });

  group('AI Response Expression Mapping Tests', () {
    test('AI response should map to correct expressions', () {
      // 测试开心表情
      expect(
        FaceExpressionExtension.fromAIResponse('我今天很开心'),
        equals(FaceExpression.happy),
      );
      
      // 测试惊讶表情
      expect(
        FaceExpressionExtension.fromAIResponse('哇，这太令人惊讶了'),
        equals(FaceExpression.surprised),
      );
      
      // 测试困倦表情
      expect(
        FaceExpressionExtension.fromAIResponse('我有点困了'),
        equals(FaceExpression.sleepy),
      );
      
      // 测试兴奋表情
      expect(
        FaceExpressionExtension.fromAIResponse('太棒了，我太兴奋了'),
        equals(FaceExpression.excited),
      );
      
      // 测试困惑表情
      expect(
        FaceExpressionExtension.fromAIResponse('我不太明白你的意思'),
        equals(FaceExpression.confused),
      );
      
      // 测试爱心表情
      expect(
        FaceExpressionExtension.fromAIResponse('我爱你'),
        equals(FaceExpression.love),
      );
      
      // 测试愤怒表情
      expect(
        FaceExpressionExtension.fromAIResponse('我很生气'),
        equals(FaceExpression.angry),
      );
      
      // 测试眨眼表情
      expect(
        FaceExpressionExtension.fromAIResponse(' wink '),
        equals(FaceExpression.winking),
      );
      
      // 测试难过表情
      expect(
        FaceExpressionExtension.fromAIResponse('我很难过'),
        equals(FaceExpression.sad),
      );
      
      // 测试思考表情
      expect(
        FaceExpressionExtension.fromAIResponse('让我想想'),
        equals(FaceExpression.thinking),
      );
      
      // 测试倾听表情
      expect(
        FaceExpressionExtension.fromAIResponse('我在听'),
        equals(FaceExpression.listening),
      );
      
      // 测试中性表情
      expect(
        FaceExpressionExtension.fromAIResponse('这是一个普通的回复'),
        equals(FaceExpression.neutral),
      );
    });
  });

  group('Performance Tests', () {
    late FaceAnimationCubit cubit;

    setUp(() {
      cubit = FaceAnimationCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('Multiple rapid expression changes should work', () {
      // 快速切换多个表情
      for (int i = 0; i < 10; i++) {
        for (final expression in FaceExpression.values) {
          cubit.updateExpression(expression);
          expect(cubit.state.config.expression, equals(expression));
        }
      }
    });

    test('Multiple rapid blinking should work', () async {
      // 快速触发多次眨眼
      for (int i = 0; i < 5; i++) {
        cubit.triggerBlink();
        expect(cubit.state.isBlinking, equals(true));
        await Future.delayed(const Duration(milliseconds: 200));
        expect(cubit.state.isBlinking, equals(false));
      }
    });
  });
}