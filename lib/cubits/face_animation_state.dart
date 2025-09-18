import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:aithings_client/models/animation_config.dart';

part 'face_animation_state.freezed.dart';

/// 面部动画状态
@freezed
class FaceAnimationState with _$FaceAnimationState {
  const factory FaceAnimationState({
    @Default(AnimationConfig()) AnimationConfig config,
    @Default(false) bool isBlinking,
    @Default(false) bool isSpeaking,
    @Default(false) bool isPressed,
    @Default(true) bool showControls,
    @Default(false) bool isConnected,
    @Default('') String statusMessage,
    @Default(0.0) double speakingAnimationValue,
  }) = _FaceAnimationState;
}