import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'animation_config.freezed.dart';
part 'animation_config.g.dart';

/// 面部表情枚举
enum FaceExpression {
  happy,     // 开心
  surprised, // 惊讶
  sleepy,    // 困倦
  excited,   // 兴奋
  confused,  // 困惑
  love,      // 爱心
  angry,     // 愤怒
  winking,   // 眨眼
  neutral,   // 中性
  speaking,  // 说话状态
  sad,       // 难过
  thinking,  // 思考
  listening  // 倾听
}

/// 动画配置类
@freezed
class AnimationConfig with _$AnimationConfig {
  const factory AnimationConfig({
    @Default(FaceExpression.neutral) FaceExpression expression,
    @Default(Colors.cyan) @ColorConverter() Color eyeColor,
    @Default(Colors.pink) @ColorConverter() Color mouthColor,
    @Default(false) bool isBlinking,
    @Default(false) bool isSpeaking,
    @Default(1.0) double animationSpeed,
    @Default(true) bool autoBlinkEnabled,
    @Default(FaceSize.medium) FaceSize faceSize,
  }) = _AnimationConfig;

  factory AnimationConfig.fromJson(Map<String, dynamic> json) =>
      _$AnimationConfigFromJson(json);
}

/// 面部尺寸枚举
enum FaceSize {
  small,
  medium,
  large
}

/// 自定义颜色转换器，用于Freezed序列化
class ColorConverter implements JsonConverter<Color, int> {
  const ColorConverter();

  @override
  Color fromJson(int json) => Color(json);

  @override
  int toJson(Color object) => object.value;
}

/// 表情扩展方法
extension FaceExpressionExtension on FaceExpression {
  /// 获取表情的显示名称
  String get displayName {
    switch (this) {
      case FaceExpression.happy:
        return '开心';
      case FaceExpression.surprised:
        return '惊讶';
      case FaceExpression.sleepy:
        return '困倦';
      case FaceExpression.excited:
        return '兴奋';
      case FaceExpression.confused:
        return '困惑';
      case FaceExpression.love:
        return '爱心';
      case FaceExpression.angry:
        return '愤怒';
      case FaceExpression.winking:
        return '眨眼';
      case FaceExpression.neutral:
        return '中性';
      case FaceExpression.speaking:
        return '说话';
      case FaceExpression.sad:
        return '难过';
      case FaceExpression.thinking:
        return '思考';
      case FaceExpression.listening:
        return '倾听';
    }
  }

  /// 获取表情对应的图标
  IconData get icon {
    switch (this) {
      case FaceExpression.happy:
        return Icons.sentiment_very_satisfied;
      case FaceExpression.surprised:
        return Icons.sentiment_very_dissatisfied;
      case FaceExpression.sleepy:
        return Icons.bedtime;
      case FaceExpression.excited:
        return Icons.celebration;
      case FaceExpression.confused:
        return Icons.help_outline;
      case FaceExpression.love:
        return Icons.favorite;
      case FaceExpression.angry:
        return Icons.sentiment_very_dissatisfied;
      case FaceExpression.winking:
        return Icons.visibility;
      case FaceExpression.neutral:
        return Icons.sentiment_neutral;
      case FaceExpression.speaking:
        return Icons.record_voice_over;
      case FaceExpression.sad:
        return Icons.sentiment_dissatisfied;
      case FaceExpression.thinking:
        return Icons.psychology;
      case FaceExpression.listening:
        return Icons.hearing;
    }
  }

  /// 根据AI回复内容智能判断表情
  static FaceExpression fromAIResponse(String content) {
    final lowerContent = content.toLowerCase();
    
    // 开心相关关键词
    if (lowerContent.contains('开心') || 
        lowerContent.contains('高兴') || 
        lowerContent.contains('快乐') ||
        lowerContent.contains('哈哈') ||
        lowerContent.contains('happy') ||
        lowerContent.contains('joy')) {
      return FaceExpression.happy;
    }
    
    // 惊讶相关关键词
    if (lowerContent.contains('惊讶') || 
        lowerContent.contains('震惊') || 
        lowerContent.contains('哇') ||
        lowerContent.contains('wow') ||
        lowerContent.contains('amazing')) {
      return FaceExpression.surprised;
    }
    
    // 困惑相关关键词
    if (lowerContent.contains('困惑') || 
        lowerContent.contains('不明白') || 
        lowerContent.contains('疑问') ||
        lowerContent.contains('什么') ||
        lowerContent.contains('confused') ||
        lowerContent.contains('不太明白') ||
        lowerContent.contains('不清楚')) {
      return FaceExpression.confused;
    }
    
    // 愤怒相关关键词
    if (lowerContent.contains('愤怒') || 
        lowerContent.contains('生气') || 
        lowerContent.contains('不满') ||
        lowerContent.contains('angry')) {
      return FaceExpression.angry;
    }
    
    // 爱心相关关键词
    if (lowerContent.contains('爱') || 
        lowerContent.contains('喜欢') || 
        lowerContent.contains('心') ||
        lowerContent.contains('love')) {
      return FaceExpression.love;
    }
    
    // 兴奋相关关键词
    if (lowerContent.contains('兴奋') || 
        lowerContent.contains('激动') || 
        lowerContent.contains('太棒了') ||
        lowerContent.contains('excited')) {
      return FaceExpression.excited;
    }
    
    // 难过相关关键词
    if (lowerContent.contains('难过') || 
        lowerContent.contains('伤心') || 
        lowerContent.contains('悲伤') ||
        lowerContent.contains('sad')) {
      return FaceExpression.sad;
    }
    
    // 困倦相关关键词
    if (lowerContent.contains('困') || 
        lowerContent.contains('累') || 
        lowerContent.contains('疲惫') ||
        lowerContent.contains('sleepy')) {
      return FaceExpression.sleepy;
    }
    
    // 眨眼相关关键词
    if (lowerContent.contains('眨眼') || 
        lowerContent.contains('wink') || 
        lowerContent.contains(';)') ||
        lowerContent.contains(';)')) {
      return FaceExpression.winking;
    }
    
    // 思考相关关键词
    if (lowerContent.contains('思考') || 
        lowerContent.contains('想想') || 
        lowerContent.contains('考虑') ||
        lowerContent.contains('think')) {
      return FaceExpression.thinking;
    }
    
    // 倾听相关关键词
    if (lowerContent.contains('听') || 
        lowerContent.contains('倾听') || 
        lowerContent.contains('listening') ||
        lowerContent.contains('hear')) {
      return FaceExpression.listening;
    }
    
    // 默认返回中性表情
    return FaceExpression.neutral;
  }
}

/// 面部尺寸扩展方法
extension FaceSizeExtension on FaceSize {
  /// 获取尺寸倍数
  double get scaleFactor {
    switch (this) {
      case FaceSize.small:
        return 0.8;
      case FaceSize.medium:
        return 2.0;
      case FaceSize.large:
        return 3.2;
    }
  }

  /// 获取显示名称
  String get displayName {
    switch (this) {
      case FaceSize.small:
        return '小';
      case FaceSize.medium:
        return '中';
      case FaceSize.large:
        return '大';
    }
  }
}