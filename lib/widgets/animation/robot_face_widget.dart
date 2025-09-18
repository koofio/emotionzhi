import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aithings_client/cubits/face_animation_cubit.dart';
import 'package:aithings_client/cubits/face_animation_state.dart';
import 'package:aithings_client/models/animation_config.dart';
import 'face_painter.dart';

/// 机器人面部组件
class RobotFaceWidget extends StatelessWidget {
  final double? width;
  final double? height;
  final bool enableTap;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress; // 添加长按回调

  const RobotFaceWidget({
    super.key,
    this.width,
    this.height,
    this.enableTap = true,
    this.onTap,
    this.onLongPress, // 添加长按回调参数
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FaceAnimationCubit, FaceAnimationState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: enableTap ? () {
            onTap?.call();
            context.read<FaceAnimationCubit>().onFaceTap();
          } : null,
          onLongPress: enableTap ? () {
            // 长按机器人面部组件可以显示日志区域
            // 此功能允许用户在需要时查看详细日志，在不需要时隐藏以获得更大视野
            onLongPress?.call(); // 调用长按回调
          } : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: width,
            height: height,
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(0), // 移除圆角，使组件完全填满
            //   color: Colors.grey.shade100,
            //   boxShadow: state.isPressed ? [] : [
            //     BoxShadow(
            //       color: Colors.black.withOpacity(0.1),
            //       blurRadius: 10,
            //       spreadRadius: 2,
            //       offset: const Offset(0, 4),
            //     ),
            //     BoxShadow(
            //       color: Colors.white.withOpacity(0.8),
            //       blurRadius: 8,
            //       spreadRadius: 1,
            //       offset: const Offset(0, -2),
            //     ),
            //   ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // 如果没有指定宽高，则使用父组件的约束
                final faceWidth = width ?? constraints.maxWidth;
                final faceHeight = height ?? constraints.maxHeight;
                
                // 确保不会超出父容器的约束
                final constrainedWidth = faceWidth > constraints.maxWidth 
                    ? constraints.maxWidth 
                    : faceWidth;
                final constrainedHeight = faceHeight > constraints.maxHeight 
                    ? constraints.maxHeight 
                    : faceHeight;
                
                // 确保宽度和高度都是有效的正数
                final validWidth = constrainedWidth > 0 ? constrainedWidth : constraints.maxWidth;
                final validHeight = constrainedHeight > 0 ? constrainedHeight : constraints.maxHeight;
                
                return CustomPaint(
                  painter: FacePainter(
                    expression: state.config.expression,
                    eyeColor: state.config.eyeColor,
                    mouthColor: state.config.mouthColor,
                    isBlinking: state.isBlinking,
                    isSpeaking: state.isSpeaking,
                    speakingAnimationValue: state.speakingAnimationValue,
                    scaleFactor: state.config.faceSize.scaleFactor,
                  ),
                  size: Size(validWidth, validHeight),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// 面部表情控制面板
class FaceControlPanel extends StatelessWidget {
  const FaceControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FaceAnimationCubit, FaceAnimationState>(
      builder: (context, state) {
        if (!state.showControls) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 表情选择
              _buildExpressionSelector(context, state),
              const SizedBox(height: 16),
              
              // 颜色控制
              _buildColorControls(context, state),
              const SizedBox(height: 16),
              
              // 尺寸控制
              _buildSizeControl(context, state),
              const SizedBox(height: 16),
              
              // 功能按钮
              _buildFunctionButtons(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpressionSelector(BuildContext context, FaceAnimationState state) {
    final expressions = [
      FaceExpression.neutral,
      FaceExpression.happy,
      FaceExpression.surprised,
      FaceExpression.excited,
      FaceExpression.love,
      FaceExpression.confused,
      FaceExpression.angry,
      FaceExpression.sleepy,
      FaceExpression.winking,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('表情', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: expressions.map((expression) {
            final isSelected = state.config.expression == expression;
            return GestureDetector(
              onTap: () {
                context.read<FaceAnimationCubit>().updateExpression(expression);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      expression.icon,
                      size: 16,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      expression.displayName,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorControls(BuildContext context, FaceAnimationState state) {
    final colors = [
      Colors.cyan,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.pink,
      Colors.amber,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('颜色', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('眼部：'),
            const SizedBox(width: 8),
            ...colors.map((color) {
              return GestureDetector(
                onTap: () {
                  context.read<FaceAnimationCubit>().updateEyeColor(color);
                },
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: state.config.eyeColor == color
                        ? Border.all(color: Colors.black, width: 2)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('嘴部：'),
            const SizedBox(width: 8),
            ...colors.map((color) {
              return GestureDetector(
                onTap: () {
                  context.read<FaceAnimationCubit>().updateMouthColor(color);
                },
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: state.config.mouthColor == color
                        ? Border.all(color: Colors.black, width: 2)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  Widget _buildSizeControl(BuildContext context, FaceAnimationState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('尺寸', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: FaceSize.values.map((size) {
            final isSelected = state.config.faceSize == size;
            return GestureDetector(
              onTap: () {
                context.read<FaceAnimationCubit>().updateFaceSize(size);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  size.displayName,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFunctionButtons(BuildContext context, FaceAnimationState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            context.read<FaceAnimationCubit>().triggerBlink();
          },
          icon: const Icon(Icons.visibility_off, size: 16),
          label: const Text('眨眼'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey.shade300,
            foregroundColor: Colors.black,
          ),
        ),
        ElevatedButton.icon(
          onPressed: () {
            context.read<FaceAnimationCubit>().toggleAutoBlinking();
          },
          icon: Icon(
            state.config.autoBlinkEnabled ? Icons.pause : Icons.play_arrow,
            size: 16,
          ),
          label: Text(state.config.autoBlinkEnabled ? '暂停' : '自动'),
          style: ElevatedButton.styleFrom(
            backgroundColor: state.config.autoBlinkEnabled 
                ? Colors.orange.shade300 
                : Colors.green.shade300,
            foregroundColor: Colors.black,
          ),
        ),
        ElevatedButton.icon(
          onPressed: () {
            context.read<FaceAnimationCubit>().reset();
          },
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('重置'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade300,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}