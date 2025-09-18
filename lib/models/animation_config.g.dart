// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'animation_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AnimationConfigImpl _$$AnimationConfigImplFromJson(
  Map<String, dynamic> json,
) => _$AnimationConfigImpl(
  expression:
      $enumDecodeNullable(_$FaceExpressionEnumMap, json['expression']) ??
      FaceExpression.neutral,
  eyeColor:
      json['eyeColor'] == null
          ? Colors.cyan
          : const ColorConverter().fromJson((json['eyeColor'] as num).toInt()),
  mouthColor:
      json['mouthColor'] == null
          ? Colors.pink
          : const ColorConverter().fromJson(
            (json['mouthColor'] as num).toInt(),
          ),
  isBlinking: json['isBlinking'] as bool? ?? false,
  isSpeaking: json['isSpeaking'] as bool? ?? false,
  animationSpeed: (json['animationSpeed'] as num?)?.toDouble() ?? 1.0,
  autoBlinkEnabled: json['autoBlinkEnabled'] as bool? ?? true,
  faceSize:
      $enumDecodeNullable(_$FaceSizeEnumMap, json['faceSize']) ??
      FaceSize.medium,
);

Map<String, dynamic> _$$AnimationConfigImplToJson(
  _$AnimationConfigImpl instance,
) => <String, dynamic>{
  'expression': _$FaceExpressionEnumMap[instance.expression]!,
  'eyeColor': const ColorConverter().toJson(instance.eyeColor),
  'mouthColor': const ColorConverter().toJson(instance.mouthColor),
  'isBlinking': instance.isBlinking,
  'isSpeaking': instance.isSpeaking,
  'animationSpeed': instance.animationSpeed,
  'autoBlinkEnabled': instance.autoBlinkEnabled,
  'faceSize': _$FaceSizeEnumMap[instance.faceSize]!,
};

const _$FaceExpressionEnumMap = {
  FaceExpression.happy: 'happy',
  FaceExpression.surprised: 'surprised',
  FaceExpression.sleepy: 'sleepy',
  FaceExpression.excited: 'excited',
  FaceExpression.confused: 'confused',
  FaceExpression.love: 'love',
  FaceExpression.angry: 'angry',
  FaceExpression.winking: 'winking',
  FaceExpression.neutral: 'neutral',
  FaceExpression.speaking: 'speaking',
  FaceExpression.sad: 'sad',
  FaceExpression.thinking: 'thinking',
  FaceExpression.listening: 'listening',
};

const _$FaceSizeEnumMap = {
  FaceSize.small: 'small',
  FaceSize.medium: 'medium',
  FaceSize.large: 'large',
};
