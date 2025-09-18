import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:aithings_client/models/conversation.dart';
import 'package:aithings_client/models/message.dart';
import 'package:aithings_client/models/xiaozhi_config.dart';
import 'package:aithings_client/providers/conversation_provider.dart';
import 'package:aithings_client/services/xiaozhi_service.dart';
import 'package:aithings_client/cubits/face_animation_cubit.dart';
import 'package:aithings_client/cubits/face_animation_state.dart';
import 'package:aithings_client/models/animation_config.dart';
import 'package:aithings_client/widgets/animation/robot_face_widget.dart';
import 'dart:async';
import 'dart:io';

/// 动画聊天界面
class AnimationCallScreen extends StatefulWidget {
  final Conversation conversation;
  final XiaozhiConfig xiaozhiConfig;

  const AnimationCallScreen({
    super.key,
    required this.conversation,
    required this.xiaozhiConfig,
  });

  @override
  State<AnimationCallScreen> createState() => _AnimationCallScreenState();
}

class _AnimationCallScreenState extends State<AnimationCallScreen>
    with SingleTickerProviderStateMixin {
  late XiaozhiService _xiaozhiService;
  late FaceAnimationCubit _faceAnimationCubit;

  bool _isConnected = false;
  bool _isRecording = false;
  bool _showLogArea = false; // 添加控制日志区域显示的变量
  String _statusText = '正在连接...';
  Timer? _callTimer;
  Duration _callDuration = Duration.zero;
  bool _serverReady = false;

  // 日志相关
  final List<String> _logMessages = [];
  final ScrollController _logScrollController = ScrollController();

  // 动画控制器
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // 强制横屏
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // 设置全屏模式，隐藏状态栏和导航栏
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );

    // 初始化动画控制器
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    // 动画大小变化，0.8 倍到 1.2 倍之间缩放
    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 初始化面部动画管理器
    _faceAnimationCubit = FaceAnimationCubit();

    // 添加初始日志
    _addLog('系统', '初始化动画聊天模式');

    // 延迟初始化小智服务，确保UI已构建
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initXiaozhiService();
    });
  }

  @override
  void dispose() {
    // 移除消息监听器，防止在Widget销毁后仍然收到消息
    _xiaozhiService.setMessageListener(null);
    
    // 恢复屏幕方向
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // 恢复系统UI模式
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    // 清理资源
    _callTimer?.cancel();
    _pulseController.dispose();
    _faceAnimationCubit.close();
    _logScrollController.dispose();

    // 停止服务
    try {
      _xiaozhiService.stopSpeaking();
      _xiaozhiService.stopPlayback();
      _xiaozhiService.disconnectVoiceCall();
      // _xiaozhiService.switchToChatMode();
    } catch (e) {
      _addLog('错误', '停止服务失败: $e');
    }

    super.dispose();
  }

  /// 初始化小智服务
  Future<void> _initXiaozhiService() async {
    _xiaozhiService = XiaozhiService(
      websocketUrl: widget.xiaozhiConfig.websocketUrl,
      macAddress: widget.xiaozhiConfig.macAddress,
      token: widget.xiaozhiConfig.token,
      sessionId: widget.conversation.id,
    );

    // 设置消息监听器
    _xiaozhiService.setMessageListener(_handleServerMessage);

    // 连接到语音通话模式
    await _connectToVoiceService();
  }

  /// 连接到语音服务
  Future<void> _connectToVoiceService() async {
    _addLog('系统', '正在连接语音服务...');
    _faceAnimationCubit.updateConnectionStatus(false, '正在连接...');

    try {
      // 检查必要参数
      if (widget.xiaozhiConfig.websocketUrl.isEmpty) {
        throw Exception('WebSocket URL 不能为空');
      }

      if (widget.xiaozhiConfig.token.isEmpty) {
        throw Exception('Token 不能为空');
      }

      await _xiaozhiService.connect();
      _addLog('系统', '已连接到语音服务');

      // 切换到语音通话模式
      await _xiaozhiService.connectVoiceCall();

      // 检查Widget是否仍然挂载，防止在销毁后调用setState
      if (!mounted) return;
      
      setState(() {
        _statusText = '已连接';
        _isConnected = true;
      });

      _faceAnimationCubit.updateConnectionStatus(true, '已连接');
      _addLog('系统', '语音服务连接成功');

      // 开始通话计时
      _startCallTimer();

      // 添加会话消息
      Provider.of<ConversationProvider>(context, listen: false).addMessage(
        conversationId: widget.conversation.id,
        role: MessageRole.assistant,
        content: '动画聊天已开始',
      );

      // 自动开始录音
      _startRecording();
    } on SocketException catch (e) {
      // 检查Widget是否仍然挂载，防止在销毁后调用setState
      if (!mounted) return;
      
      setState(() {
        _statusText = '网络连接失败';
        _isConnected = false;
      });

      _faceAnimationCubit.updateConnectionStatus(false, '网络连接失败');
      _addLog('错误', '网络连接失败: $e');
    } on TimeoutException catch (e) {
      // 检查Widget是否仍然挂载，防止在销毁后调用setState
      if (!mounted) return;
      
      setState(() {
        _statusText = '连接超时';
        _isConnected = false;
      });

      _faceAnimationCubit.updateConnectionStatus(false, '连接超时');
      _addLog('错误', '连接超时: $e');
    } catch (e) {
      // 检查Widget是否仍然挂载，防止在销毁后调用setState
      if (!mounted) return;
      
      setState(() {
        _statusText = '连接失败';
        _isConnected = false;
      });

      _faceAnimationCubit.updateConnectionStatus(false, '连接失败');
      _addLog('错误', '连接失败: $e');
    }
  }

  /// 处理服务器消息
  void _handleServerMessage(dynamic message) {
    // 检查Widget是否仍然挂载，防止在销毁后调用setState
    if (!mounted) return;
    
    if (message is Map<String, dynamic> && message['type'] == 'hello') {
      _addLog('服务器', '收到hello消息');
      setState(() {
        _serverReady = true;
      });
    } else if (message is Map<String, dynamic> && message['type'] == 'tts') {
      // AI回复消息
      _addLog('AI回复', message['text']);

      // 根据回复内容更新表情
      _faceAnimationCubit.updateExpressionFromAIResponse(message['text']);

      // 添加到对话记录
      Provider.of<ConversationProvider>(context, listen: false).addMessage(
        conversationId: widget.conversation.id,
        role: MessageRole.assistant,
        content: message['text'],
      );
    } else {
      _addLog('系统错误:', message.toString());
    }
  }

  /// 开始录音
  void _startRecording() {
    if (_isRecording || !_isConnected) return;

    setState(() {
      _isRecording = true;
    });

    _addLog('用户', '开始录音...');
    _faceAnimationCubit.updateExpression(FaceExpression.neutral);

    try {
      _xiaozhiService
          .startListeningCall()
          .then((_) {
            // 检查Widget是否仍然挂载，防止在销毁后调用setState
            if (!mounted) return;
            _addLog('用户', '录音中...');
          })
          .catchError((e) {
            // 检查Widget是否仍然挂载，防止在销毁后调用setState
            if (!mounted) return;
            _addLog('错误', '录音失败: $e');
            setState(() {
              _isRecording = false;
            });
          });
    } catch (e) {
      _addLog('错误', '录音失败: $e');
      setState(() {
        _isRecording = false;
      });

      // 显示错误提示
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('录音失败: $e')));
      }
    }
  }

  /// 停止录音
  void _stopRecording() {
    if (!_isRecording) return;

    setState(() {
      _isRecording = false;
    });

    _addLog('用户', '停止录音');

    try {
      _xiaozhiService.stopListeningCall();
    } catch (e) {
      _addLog('错误', '停止录音失败: $e');

      // 显示错误提示
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('停止录音失败: $e')));
      }
    }
  }

  /// 发送打断消息
  void _sendInterrupt() {
    _xiaozhiService.sendAbortMessage();
    _addLog('用户', '发送打断信号');
    _faceAnimationCubit.updateExpression(FaceExpression.surprised);
  }

  /// 开始通话计时
  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // 检查Widget是否仍然挂载，防止在销毁后调用setState
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _callDuration = Duration(seconds: timer.tick);
      });
    });
  }

  /// 添加日志
  void _addLog(String source, String message) {
    // 检查Widget是否仍然挂载，防止在销毁后调用setState
    if (!mounted) return;
    
    setState(() {
      final timestamp = DateTime.now().toString().substring(11, 19);
      _logMessages.add('$source: $message');
      // _logMessages.add('[$timestamp] $source: $message');
    });

    // 自动滚动到底部
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollController.hasClients) {
        _logScrollController.animateTo(
          _logScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// 格式化通话时长
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: null, // 移除顶部导航栏，实现全屏沉浸式体验
      body: BlocProvider.value(
        value: _faceAnimationCubit,
        child: Row(
          children: [
            // 左侧动画区域 (3/5)
            Expanded(
              flex: _showLogArea ? 4 : 5, // 根据日志区域是否显示调整比例
              child: _buildAnimationArea(),
            ),

            // 右侧日志区域 (2/5) - 根据_showLogArea变量决定是否显示
            if (_showLogArea) Expanded(flex: 2, child: _buildLogArea()),
          ],
        ),
      ),
    );
  }

  /// 构建动画区域
  Widget _buildAnimationArea() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // 修复：将单个颜色改为颜色列表
          colors: [Colors.grey.shade100, Colors.grey.shade100],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // 顶部状态栏，退出箭头
            // _buildTopStatusBar(),

            // 中间动画区域
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 机器人头像
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _isRecording ? _pulseAnimation.value : 1.0,
                            child: RobotFaceWidget(
                              // 移除了固定的width和height，让组件自适应父组件的尺寸
                              enableTap: true,
                              onLongPress: () {
                                // 长按机器人面部组件切换日志区域显示
                                setState(() {
                                  _showLogArea = !_showLogArea;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    // const SizedBox(height: 24),

                    // // 对话标题
                    // Text(
                    //   widget.conversation.title,
                    //   style: const TextStyle(
                    //     fontSize: 12,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.black87,
                    //   ),
                    // ),

                    // const SizedBox(height: 8),

                    // // 连接状态
                    // BlocBuilder<FaceAnimationCubit, FaceAnimationState>(
                    //   builder: (context, state) {
                    //     return Container(
                    //       padding: const EdgeInsets.symmetric(
                    //         horizontal: 16,
                    //         vertical: 8,
                    //       ),
                    //       decoration: BoxDecoration(
                    //         color: state.isConnected
                    //             ? Colors.green.withOpacity(0.2)
                    //             : Colors.red.withOpacity(0.2),
                    //         borderRadius: BorderRadius.circular(20),
                    //         border: Border.all(
                    //           color: state.isConnected
                    //               ? Colors.green
                    //               : Colors.red,
                    //           width: 1,
                    //         ),
                    //       ),
                    //       child: Row(
                    //         mainAxisSize: MainAxisSize.min,
                    //         children: [
                    //           Icon(
                    //             state.isConnected
                    //                 ? Icons.check_circle
                    //                 : Icons.error_outline,
                    //             color: state.isConnected
                    //                 ? Colors.green
                    //                 : Colors.red,
                    //             size: 16,
                    //           ),
                    //           const SizedBox(width: 8),
                    //           Text(
                    //             state.statusMessage,
                    //             style: TextStyle(
                    //               color: state.isConnected
                    //                   ? Colors.green
                    //                   : Colors.red,
                    //               fontWeight: FontWeight.w500,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     );
                    //   },
                    // ),

                    // const SizedBox(height: 16),

                    // // 通话时长
                    // Text(
                    //   '通话时长: ${_formatDuration(_callDuration)}',
                    //   style: TextStyle(
                    //     color: Colors.grey.shade600,
                    //     fontSize: 16,
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),

            // 底部控制按钮
            // _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  /// 构建顶部状态栏
  Widget _buildTopStatusBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 返回按钮
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.8),
              foregroundColor: Colors.black,
            ),
          ),

          const Spacer(),

          // 录音状态指示器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:
                  _isRecording
                      ? Colors.red.withOpacity(0.8)
                      : Colors.grey.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isRecording ? Icons.mic : Icons.mic_off,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  _isRecording ? '录音中' : '静音',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建底部控制按钮
  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 挂断按钮
          _buildControlButton(
            icon: Icons.call_end,
            color: Colors.white,
            backgroundColor: Colors.red,
            onPressed: () {
              Navigator.pop(context);
            },
          ),

          // 录音按钮
          _buildControlButton(
            icon: _isRecording ? Icons.pause : Icons.mic,
            color: Colors.white,
            backgroundColor: _isRecording ? Colors.orange : Colors.green,
            onPressed: _isRecording ? _stopRecording : _startRecording,
          ),

          // 打断按钮
          _buildControlButton(
            icon: Icons.pan_tool,
            color: Colors.white,
            backgroundColor: Colors.blue,
            onPressed: _sendInterrupt,
          ),
          // 切换日志区域显示按钮
          IconButton(
            onPressed: () {
              setState(() {
                _showLogArea = !_showLogArea;
              });
            },
            icon: Icon(_showLogArea ? Icons.visibility_off : Icons.visibility),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.8),
              foregroundColor: Colors.black,
            ),
            tooltip: _showLogArea ? '隐藏日志' : '显示日志',
          ),
        ],
      ),
    );
  }

  /// 构建控制按钮
  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      // width: 56,
      // height: 56,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(icon, color: color, size: 28),
        ),
      ),
    );
  }

  /// 构建日志区域
  Widget _buildLogArea() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(left: BorderSide(color: Colors.grey.shade300, width: 1)),
      ),
      child: Column(
        children: [
          // 日志标题
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: Icons.call_end,
                  color: Colors.white,
                  backgroundColor: Colors.red,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                // 录音按钮
                _buildControlButton(
                  icon: _isRecording ? Icons.pause : Icons.mic,
                  color: Colors.white,
                  backgroundColor: _isRecording ? Colors.orange : Colors.green,
                  onPressed: _isRecording ? _stopRecording : _startRecording,
                ),

                // 打断按钮
                _buildControlButton(
                  icon: Icons.pan_tool,
                  color: Colors.white,
                  backgroundColor: Colors.blue,
                  onPressed: _sendInterrupt,
                ),

                // 切换日志区域显示按钮
                _buildControlButton(
                  icon: Icons.visibility_off,
                  color: Colors.white,
                  backgroundColor: Colors.grey,
                  onPressed: () {
                    setState(() {
                      _showLogArea = !_showLogArea;
                    });
                  },
                ),

                // const Spacer(),
                // IconButton(
                //   onPressed: () {
                //     setState(() {
                //       _logMessages.clear();
                //     });
                //     _addLog('系统', '日志已清空');
                //   },
                //   icon: const Icon(Icons.clear_all, size: 18),
                //   tooltip: '清空日志',
                // ),
              ],
            ),
          ),

          // 日志列表
          Expanded(
            child: ListView.builder(
              controller: _logScrollController,
              padding: const EdgeInsets.all(8),
              itemCount: _logMessages.length,
              itemBuilder: (context, index) {
                final message = _logMessages[index];
                final isSystemMessage = message.contains('系统:');
                final isErrorMessage = message.contains('错误:');
                final isUserMessage = message.contains('用户:');

                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isErrorMessage
                            ? Colors.red.shade50
                            : isSystemMessage
                            ? Colors.blue.shade50
                            : isUserMessage
                            ? Colors.green.shade50
                            : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          isErrorMessage
                              ? Colors.red.shade700
                              : isSystemMessage
                              ? Colors.blue.shade700
                              : isUserMessage
                              ? Colors.green.shade700
                              : Colors.grey.shade700,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
