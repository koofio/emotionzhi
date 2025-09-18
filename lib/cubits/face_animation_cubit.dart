import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aithings_client/models/animation_config.dart';
import 'face_animation_state.dart';
import 'dart:async';
import 'dart:math' as math;

/// 面部动画状态管理器
class FaceAnimationCubit extends Cubit<FaceAnimationState> {
  Timer? _blinkTimer;
  Timer? _speakingTimer;
  final math.Random _random = math.Random();

  FaceAnimationCubit() : super(const FaceAnimationState()) {
    _startAutoBlinking();
  }

  /// 更新表情
  void updateExpression(FaceExpression expression) {
    final newConfig = state.config.copyWith(expression: expression);
    emit(state.copyWith(config: newConfig));
  }

  /// 根据AI回复内容智能更新表情
  void updateExpressionFromAIResponse(String content) {
    final expression = FaceExpressionExtension.fromAIResponse(content);
    updateExpression(expression);
  }

  /// 更新眼部颜色
  void updateEyeColor(Color color) {
    final newConfig = state.config.copyWith(eyeColor: color);
    emit(state.copyWith(config: newConfig));
  }

  /// 更新嘴部颜色
  void updateMouthColor(Color color) {
    final newConfig = state.config.copyWith(mouthColor: color);
    emit(state.copyWith(config: newConfig));
  }

  /// 更新面部尺寸
  void updateFaceSize(FaceSize size) {
    final newConfig = state.config.copyWith(faceSize: size);
    emit(state.copyWith(config: newConfig));
  }

  /// 触发眨眼动画
  void triggerBlink() {
    if (state.isBlinking) return;
    
    emit(state.copyWith(isBlinking: true));
    
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!isClosed) {
        emit(state.copyWith(isBlinking: false));
      }
    });
  }

  /// 开始说话动画
  void startSpeaking() {
    if (state.isSpeaking) return;
    
    final newConfig = state.config.copyWith(
      expression: FaceExpression.speaking,
      isSpeaking: true,
    );
    emit(state.copyWith(
      config: newConfig,
      isSpeaking: true,
      speakingAnimationValue: 0.0,
    ));
    
    // 启动说话动画定时器
    _speakingTimer?.cancel();
    _speakingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!state.isSpeaking) {
        timer.cancel();
        return;
      }
      
      // 模拟说话时的嘴部动画
      final animationValue = 0.5 + 0.5 * math.sin(timer.tick * 0.5);
      emit(state.copyWith(speakingAnimationValue: animationValue));
    });
  }

  /// 停止说话动画
  void stopSpeaking() {
    _speakingTimer?.cancel();
    
    final newConfig = state.config.copyWith(
      expression: FaceExpression.neutral,
      isSpeaking: false,
    );
    emit(state.copyWith(
      config: newConfig,
      isSpeaking: false,
      speakingAnimationValue: 0.0,
    ));
  }

  /// 点击面部响应
  void onFaceTap() {
    emit(state.copyWith(isPressed: true));
    
    // 循环切换表情
    _cycleExpression();
    
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!isClosed) {
        emit(state.copyWith(isPressed: false));
      }
    });
  }

  /// 循环切换表情
  void _cycleExpression() {
    final expressions = [
      FaceExpression.happy,
      FaceExpression.surprised,
      FaceExpression.excited,
      FaceExpression.love,
      FaceExpression.winking,
      FaceExpression.neutral,
    ];
    
    final currentIndex = expressions.indexOf(state.config.expression);
    final nextIndex = (currentIndex + 1) % expressions.length;
    updateExpression(expressions[nextIndex]);
  }

  /// 更新连接状态
  void updateConnectionStatus(bool isConnected, [String? statusMessage]) {
    emit(state.copyWith(
      isConnected: isConnected,
      statusMessage: statusMessage ?? (isConnected ? '已连接' : '未连接'),
    ));
  }

  /// 切换控件显示
  void toggleControls() {
    emit(state.copyWith(showControls: !state.showControls));
  }

  /// 启用/禁用自动眨眼
  void toggleAutoBlinking() {
    final newConfig = state.config.copyWith(
      autoBlinkEnabled: !state.config.autoBlinkEnabled,
    );
    emit(state.copyWith(config: newConfig));
    
    if (newConfig.autoBlinkEnabled) {
      _startAutoBlinking();
    } else {
      _stopAutoBlinking();
    }
  }

  /// 开始自动眨眼
  void _startAutoBlinking() {
    _stopAutoBlinking();
    _scheduleNextBlink();
  }

  /// 停止自动眨眼
  void _stopAutoBlinking() {
    _blinkTimer?.cancel();
    _blinkTimer = null;
  }

  /// 安排下一次眨眼
  void _scheduleNextBlink() {
    if (!state.config.autoBlinkEnabled) return;
    
    // 随机间隔2-5秒
    final delay = Duration(milliseconds: 2000 + _random.nextInt(3000));
    
    _blinkTimer = Timer(delay, () {
      if (!isClosed && state.config.autoBlinkEnabled) {
        triggerBlink();
        _scheduleNextBlink();
      }
    });
  }

  /// 重置为默认状态
  void reset() {
    _speakingTimer?.cancel();
    
    emit(const FaceAnimationState());
    _startAutoBlinking();
  }

  @override
  Future<void> close() {
    _blinkTimer?.cancel();
    _speakingTimer?.cancel();
    return super.close();
  }
}