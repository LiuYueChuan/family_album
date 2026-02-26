import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RemoteAssistService {
  static const String apiBaseUrl = 'http://localhost:8080';
  static const String deviceId = 'tv_living_room'; // TV设备ID
  
  Timer? _heartbeatTimer;
  Timer? _commandPollTimer;
  
  // 远程控制回调
  Function(String)? onRemoteCommand;
  
  /// 启动远程协助服务
  void start({Function(String)? onCommand}) {
    onRemoteCommand = onCommand;
    
    // 注册设备
    _registerDevice();
    
    // 启动心跳
    _startHeartbeat();
    
    // 启动指令轮询
    _startCommandPolling();
  }
  
  /// 停止服务
  void stop() {
    _heartbeatTimer?.cancel();
    _commandPollTimer?.cancel();
  }
  
  /// 注册设备
  Future<void> _registerDevice() async {
    try {
      await http.post(
        Uri.parse('$apiBaseUrl/album/remote/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'deviceId': deviceId,
          'deviceType': 'android_tv',
        }),
      );
    } catch (e) {
      print('设备注册失败: $e');
    }
  }
  
  /// 启动心跳
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(Duration(seconds: 30), (timer) async {
      try {
        await http.post(
          Uri.parse('$apiBaseUrl/album/remote/heartbeat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'deviceId': deviceId}),
        );
      } catch (e) {
        print('心跳失败: $e');
      }
    });
  }
  
  /// 启动指令轮询
  void _startCommandPolling() {
    _commandPollTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
      try {
        final response = await http.get(
          Uri.parse('$apiBaseUrl/album/remote/command/$deviceId'),
          headers: {'Content-Type': 'application/json'},
        );
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final command = data['data'];
          
          if (command != null && command.isNotEmpty) {
            print('收到远程指令: $command');
            onRemoteCommand?.call(command);
          }
        }
      } catch (e) {
        print('指令轮询失败: $e');
      }
    });
  }
  
  /// 支持的远程指令：
  /// - next: 下一张
  /// - prev: 上一张
  /// - pause: 暂停
  /// - play: 播放
  /// - volume_up: 音量+
  /// - volume_down: 音量-
  /// - home: 返回首页
}

/// TV端集成示例
class PhotoViewerWithRemote extends StatefulWidget {
  @override
  _PhotoViewerWithRemoteState createState() => _PhotoViewerWithRemoteState();
}

class _PhotoViewerWithRemoteState extends State<PhotoViewerWithRemote> {
  final RemoteAssistService _remoteService = RemoteAssistService();
  
  @override
  void initState() {
    super.initState();
    _remoteService.start(onCommand: _handleRemoteCommand);
  }
  
  @override
  void dispose() {
    _remoteService.stop();
    super.dispose();
  }
  
  void _handleRemoteCommand(String command) {
    switch (command) {
      case 'next':
        // 下一张
        break;
      case 'prev':
        // 上一张
        break;
      case 'pause':
        // 暂停
        break;
      case 'play':
        // 播放
        break;
      case 'volume_up':
        // 音量+
        break;
      case 'volume_down':
        // 音量-
        break;
      case 'home':
        // 返回首页
        Navigator.of(context).pop();
        break;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(); // 实际UI
  }
}
