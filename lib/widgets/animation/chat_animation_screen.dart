import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/chat_animation_cubit.dart';
import '../../models/animation_config.dart';
import 'robot_face_widget.dart';

class ChatAnimationScreen extends StatelessWidget {
  final VoidCallback? onTap;
  final bool showControls;
  final Color? backgroundColor;

  const ChatAnimationScreen({
    Key? key,
    this.onTap,
    this.showControls = false,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? Colors.black,
      body: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            children: [
              // 返回按钮
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 30),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              
              // 主要动画区域
              Expanded(
                child: Center(
                  child: BlocBuilder<ChatAnimationCubit, ChatAnimationState>(
                    builder: (context, state) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // 机器人脸部动画
                          Container(
                            width: 200,
                            height: 200,
                            child: RobotFaceWidget(
                              size: 200,
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // 状态指示器
                          _buildStatusIndicator(state),
                          
                          const SizedBox(height: 20),
                          
                          // 表情描述
                          Text(
                            _getExpressionDescription(state.currentExpression),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              
              // 控制面板（可选）
              if (showControls) _buildControlPanel(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(ChatAnimationState state) {
    String status;
    Color statusColor;
    
    if (!state.isConnected) {
      status = '连接中断';
      statusColor = Colors.red;
    } else if (state.isSpeaking) {
      status = '正在说话';
      statusColor = Colors.green;
    } else if (state.isListening) {
      status = '正在倾听';
      statusColor = Colors.blue;
    } else if (state.isThinking) {
      status = '正在思考';
      statusColor = Colors.orange;
    } else {
      status = '待机中';
      statusColor = Colors.grey;
    }
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          status,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildControlPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '动画控制面板',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // 表情控制按钮
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildControlButton(
                context,
                '中性',
                () => context.read<ChatAnimationCubit>().updateExpression(FaceExpression.neutral),
              ),
              _buildControlButton(
                context,
                '开心',
                () => context.read<ChatAnimationCubit>().setHappy(),
              ),
              _buildControlButton(
                context,
                '难过',
                () => context.read<ChatAnimationCubit>().setSad(),
              ),
              _buildControlButton(
                context,
                '惊讶',
                () => context.read<ChatAnimationCubit>().setSurprised(),
              ),
              _buildControlButton(
                context,
                '生气',
                () => context.read<ChatAnimationCubit>().setAngry(),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // 状态控制按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                context,
                '说话',
                () => context.read<ChatAnimationCubit>().setSpeaking(true),
              ),
              _buildControlButton(
                context,
                '倾听',
                () => context.read<ChatAnimationCubit>().setListening(true),
              ),
              _buildControlButton(
                context,
                '思考',
                () => context.read<ChatAnimationCubit>().setThinking(true),
              ),
              _buildControlButton(
                context,
                '重置',
                () => context.read<ChatAnimationCubit>().reset(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(BuildContext context, String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  String _getExpressionDescription(FaceExpression expression) {
    switch (expression) {
      case FaceExpression.neutral:
        return '平静的表情';
      case FaceExpression.happy:
        return '开心的表情';
      case FaceExpression.sad:
        return '难过的表情';
      case FaceExpression.surprised:
        return '惊讶的表情';
      case FaceExpression.angry:
        return '生气的表情';
      case FaceExpression.thinking:
        return '思考的表情';
      case FaceExpression.speaking:
        return '说话的表情';
      case FaceExpression.listening:
        return '倾听的表情';
      case FaceExpression.sleepy:
        return '困倦的表情';
      case FaceExpression.excited:
        return '兴奋的表情';
      case FaceExpression.confused:
        return '困惑的表情';
      case FaceExpression.love:
        return '爱心的表情';
      case FaceExpression.winking:
        return '眨眼的表情';
    }
  }
}