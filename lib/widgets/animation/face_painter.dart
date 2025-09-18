import 'package:flutter/material.dart';
import 'package:aithings_client/models/animation_config.dart';

/// 面部自定义绘制器
class FacePainter extends CustomPainter {
  final FaceExpression expression;
  final Color eyeColor;
  final Color mouthColor;
  final bool isBlinking;
  final bool isSpeaking;
  final double speakingAnimationValue;
  final double scaleFactor;

  FacePainter({
    required this.expression,
    required this.eyeColor,
    required this.mouthColor,
    this.isBlinking = false,
    this.isSpeaking = false,
    this.speakingAnimationValue = 0.0,
    this.scaleFactor = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = scaleFactor;
    
    // 绘制眼睛
    _drawEyes(canvas, center, scale);
    
    // 绘制嘴巴
    _drawMouth(canvas, center, scale);
  }

  /// 绘制眼睛
  void _drawEyes(Canvas canvas, Offset center, double scale) {
    final eyeRadius = 40.0 * scale;
    final eyeSpacing = 80.0 * scale;
    final blinkScale = isBlinking ? 0.1 : 1.0;
    
    final leftEyeCenter = Offset(center.dx - eyeSpacing, center.dy - 20 * scale);
    final rightEyeCenter = Offset(center.dx + eyeSpacing, center.dy - 20 * scale);
    
    // 眼睛背景
    final eyePaint = Paint()
      ..color = eyeColor
      ..style = PaintingStyle.fill;
    
    final eyeShadowPaint = Paint()
      ..color = eyeColor.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    
    // 左眼
    final leftEyeRect = Rect.fromCenter(
      center: leftEyeCenter,
      width: eyeRadius * 2,
      height: eyeRadius * 2 * blinkScale,
    );
    
    // 右眼
    final rightEyeRect = Rect.fromCenter(
      center: rightEyeCenter,
      width: eyeRadius * 2,
      height: eyeRadius * 2 * blinkScale,
    );
    
    // 绘制眼部阴影
    canvas.drawOval(leftEyeRect, eyeShadowPaint);
    canvas.drawOval(rightEyeRect, eyeShadowPaint);
    
    // 绘制眼部主体
    canvas.drawOval(leftEyeRect, eyePaint);
    canvas.drawOval(rightEyeRect, eyePaint);
    
    // 绘制瞳孔（仅在不眨眼时）
    if (blinkScale > 0.5) {
      _drawPupils(canvas, leftEyeCenter, rightEyeCenter, scale);
    }
  }

  /// 绘制瞳孔
  void _drawPupils(Canvas canvas, Offset leftCenter, Offset rightCenter, double scale) {
    double pupilSize = 15.0 * scale;
    double pupilOffsetX = 0.0;
    double pupilOffsetY = 0.0;
    bool showLeftPupil = true;
    bool showRightPupil = true;
    bool showHeart = false;
    
    switch (expression) {
      case FaceExpression.happy:
        pupilSize = 12.0 * scale;
        break;
      case FaceExpression.surprised:
        pupilSize = 18.0 * scale;
        break;
      case FaceExpression.sleepy:
        pupilSize = 10.0 * scale;
        pupilOffsetY = 3.0 * scale;
        break;
      case FaceExpression.excited:
        pupilSize = 15.0 * scale;
        break;
      case FaceExpression.confused:
        pupilOffsetX = 4.0 * scale;
        break;
      case FaceExpression.love:
        pupilSize = 10.0 * scale;
        showHeart = true;
        break;
      case FaceExpression.angry:
        pupilSize = 12.0 * scale;
        pupilOffsetX = 2.0 * scale;
        break;
      case FaceExpression.winking:
        showLeftPupil = false; // 左眼闭合
        pupilSize = 18.0 * scale; // 右眼放大
        break;
      case FaceExpression.neutral:
      case FaceExpression.speaking:
        pupilSize = 15.0 * scale;
        break;
      case FaceExpression.sad:
        pupilSize = 12.0 * scale;
        pupilOffsetY = 2.0 * scale;
        break;
      case FaceExpression.thinking:
        pupilOffsetX = -3.0 * scale;
        pupilOffsetY = -2.0 * scale;
        break;
      case FaceExpression.listening:
        pupilSize = 16.0 * scale;
        break;
    }
    
    final pupilPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    final pupilHighlightPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    // 绘制左瞳孔
    if (showLeftPupil) {
      final leftPupilCenter = Offset(
        leftCenter.dx - pupilOffsetX + pupilOffsetX,
        leftCenter.dy + pupilOffsetY,
      );
      
      canvas.drawCircle(leftPupilCenter, pupilSize, pupilPaint);
      
      if (showHeart) {
        _drawHeart(canvas, leftPupilCenter, pupilSize * 0.8);
      } else {
        // 瞳孔高光
        canvas.drawCircle(
          Offset(leftPupilCenter.dx - pupilSize * 0.3, leftPupilCenter.dy - pupilSize * 0.3),
          pupilSize * 0.3,
          pupilHighlightPaint,
        );
      }
    }
    
    // 绘制右瞳孔
    if (showRightPupil) {
      final rightPupilCenter = Offset(
        rightCenter.dx + pupilOffsetX - pupilOffsetX,
        rightCenter.dy + pupilOffsetY,
      );
      
      canvas.drawCircle(rightPupilCenter, pupilSize, pupilPaint);
      
      if (showHeart) {
        _drawHeart(canvas, rightPupilCenter, pupilSize * 0.8);
      } else {
        // 瞳孔高光
        canvas.drawCircle(
          Offset(rightPupilCenter.dx - pupilSize * 0.3, rightPupilCenter.dy - pupilSize * 0.3),
          pupilSize * 0.3,
          pupilHighlightPaint,
        );
      }
    }
  }

  /// 绘制爱心
  void _drawHeart(Canvas canvas, Offset center, double size) {
    final heartPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    
    final heartPath = Path();
    
    heartPath.moveTo(center.dx, center.dy + size * 0.3);
    heartPath.cubicTo(
      center.dx - size * 0.5, center.dy - size * 0.2,
      center.dx - size, center.dy + size * 0.3,
      center.dx, center.dy + size * 0.8,
    );
    heartPath.cubicTo(
      center.dx + size, center.dy + size * 0.3,
      center.dx + size * 0.5, center.dy - size * 0.2,
      center.dx, center.dy + size * 0.3,
    );
    
    canvas.drawPath(heartPath, heartPaint);
  }

  /// 绘制嘴巴
  void _drawMouth(Canvas canvas, Offset center, double scale) {
    final mouthCenter = Offset(center.dx, center.dy + 40 * scale);
    final mouthPaint = Paint()
      ..color = mouthColor
      ..strokeWidth = 4.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    if (isSpeaking) {
      _drawSpeakingMouth(canvas, mouthCenter, scale);
      return;
    }
    
    switch (expression) {
      case FaceExpression.happy:
        _drawHappyMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.surprised:
        _drawSurprisedMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.sleepy:
        _drawSleepyMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.excited:
        _drawExcitedMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.confused:
        _drawConfusedMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.love:
        _drawLoveMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.angry:
        _drawAngryMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.winking:
        _drawWinkingMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.neutral:
      case FaceExpression.speaking:
        _drawNeutralMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.sad:
        _drawSadMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.thinking:
        _drawThinkingMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
      case FaceExpression.listening:
        _drawListeningMouth(canvas, mouthCenter, scale, mouthPaint);
        break;
    }
  }

  /// 绘制开心的嘴巴
  void _drawHappyMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 20.0 * scale;
    final height = 15.0 * scale;
    
    path.moveTo(center.dx - width, center.dy);
    path.quadraticBezierTo(center.dx, center.dy + height, center.dx + width, center.dy);
    canvas.drawPath(path, paint);
  }

  /// 绘制惊讶的嘴巴
  void _drawSurprisedMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    paint.style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 15.0 * scale, height: 20.0 * scale),
      paint,
    );
  }

  /// 绘制困倦的嘴巴
  void _drawSleepyMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - 10.0 * scale, center.dy),
      Offset(center.dx + 10.0 * scale, center.dy),
      paint,
    );
  }

  /// 绘制兴奋的嘴巴
  void _drawExcitedMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    paint.style = PaintingStyle.fill;
    final rect = Rect.fromCenter(center: center, width: 25.0 * scale, height: 20.0 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(5.0 * scale)), paint);
  }

  /// 绘制困惑的嘴巴
  void _drawConfusedMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 15.0 * scale;
    final amplitude = 5.0 * scale;
    
    path.moveTo(center.dx - width, center.dy - amplitude / 2);
    path.quadraticBezierTo(center.dx - width / 2, center.dy + amplitude, center.dx, center.dy - amplitude / 2);
    path.quadraticBezierTo(center.dx + width / 2, center.dy + amplitude, center.dx + width, center.dy - amplitude / 2);
    canvas.drawPath(path, paint);
  }

  /// 绘制爱心嘴巴
  void _drawLoveMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    paint.style = PaintingStyle.fill;
    _drawHeart(canvas, center, 8.0 * scale);
  }

  /// 绘制愤怒的嘴巴
  void _drawAngryMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 20.0 * scale;
    final height = 10.0 * scale;
    
    // 倒置的笑容（皱眉）
    path.moveTo(center.dx - width, center.dy);
    path.quadraticBezierTo(center.dx, center.dy - height, center.dx + width, center.dy);
    canvas.drawPath(path, paint);
  }

  /// 绘制眨眼嘴巴
  void _drawWinkingMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 15.0 * scale;
    final height = 8.0 * scale;
    
    path.moveTo(center.dx - width, center.dy);
    path.quadraticBezierTo(center.dx, center.dy + height, center.dx + width, center.dy);
    canvas.drawPath(path, paint);
  }

  /// 绘制中性嘴巴
  void _drawNeutralMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - 8.0 * scale, center.dy),
      Offset(center.dx + 8.0 * scale, center.dy),
      paint,
    );
  }

  /// 绘制说话时的嘴巴
  void _drawSpeakingMouth(Canvas canvas, Offset center, double scale) {
    final speakingPaint = Paint()
      ..color = mouthColor
      ..style = PaintingStyle.fill;
    
    // 根据动画值调整嘴巴大小
    final animatedScale = 0.8 + (speakingAnimationValue * 0.4);
    final width = 12.0 * scale * animatedScale;
    final height = 18.0 * scale * animatedScale;
    
    canvas.drawOval(
      Rect.fromCenter(center: center, width: width, height: height),
      speakingPaint,
    );
  }

  /// 绘制难过的嘴巴
  void _drawSadMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 20.0 * scale;
    final height = 10.0 * scale;
    
    // 向下的弧线
    path.moveTo(center.dx - width, center.dy + height);
    path.quadraticBezierTo(center.dx, center.dy - height, center.dx + width, center.dy + height);
    canvas.drawPath(path, paint);
  }

  /// 绘制思考的嘴巴
  void _drawThinkingMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    // 绘制一个小圆圈表示"嗯..."
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(center, 6.0 * scale, paint);
  }

  /// 绘制倾听的嘴巴
  void _drawListeningMouth(Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path();
    final width = 15.0 * scale;
    final height = 8.0 * scale;
    
    // 稍微向上的弧线，表示专注
    path.moveTo(center.dx - width, center.dy);
    path.quadraticBezierTo(center.dx, center.dy + height / 2, center.dx + width, center.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}