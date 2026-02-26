import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VoiceMessagesPage extends StatefulWidget {
  const VoiceMessagesPage({super.key});

  @override
  State<VoiceMessagesPage> createState() => _VoiceMessagesPageState();
}

class _VoiceMessagesPageState extends State<VoiceMessagesPage> {
  // 后端 API 地址（通过网关访问）
  static const String apiBaseUrl = 'http://localhost:8080'; // Gateway 地址
  
  List<Map<String, dynamic>> messages = [];
  bool isLoading = true;
  String? errorMessage;
  
  int? playingIndex;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  // 从后端获取语音留言列表
  Future<void> _fetchMessages() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/album/voice-messages'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          messages = List<Map<String, dynamic>>.from(data['data'] ?? []);
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = '获取留言失败: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = '网络错误: $e';
        isLoading = false;
      });
    }
  }

  // 标记留言为已播放
  Future<void> _markAsPlayed(int index) async {
    final msg = messages[index];
    final msgId = msg['id'];
    if (msgId == null) return;

    try {
      await http.post(
        Uri.parse('$apiBaseUrl/album/voice-messages/$msgId/mark-played'),
        headers: {'Content-Type': 'application/json'},
      );
      
      setState(() {
        messages[index]['isPlayed'] = true;
      });
    } catch (e) {
      debugPrint('标记已播放失败: $e');
    }
  }

  // 播放/暂停语音
  void _togglePlay(int index) async {
    if (playingIndex == index) {
      // 暂停当前播放
      setState(() {
        playingIndex = null;
        isPlaying = false;
      });
    } else {
      // 播放新的
      setState(() {
        playingIndex = index;
        isPlaying = true;
      });
      
      // 标记为已播放
      if (!messages[index]['isPlayed']) {
        await _markAsPlayed(index);
      }
      
      // TODO: 实际播放音频文件
      // 这里可以集成 audioplayers 插件播放 messages[index]['audioUrl']
      _simulatePlayback(index);
    }
  }

  // 模拟播放（实际项目中替换为真实音频播放）
  void _simulatePlayback(int index) async {
    final duration = _parseDuration(messages[index]['duration'] ?? '0:15');
    await Future.delayed(Duration(seconds: duration));
    
    if (mounted && playingIndex == index) {
      setState(() {
        playingIndex = null;
        isPlaying = false;
      });
    }
  }

  // 解析时长字符串 "0:15" -> 15秒
  int _parseDuration(String duration) {
    final parts = duration.split(':');
    if (parts.length == 2) {
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }
    return 15;
  }

  @override
  Widget build(BuildContext context) {
    // 加载中
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 20),
              Text('加载留言中...', style: TextStyle(color: Colors.white, fontSize: 24)),
            ],
          ),
        ),
      );
    }

    // 错误
    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, size: 32),
            label: const Text('返回', style: TextStyle(fontSize: 24)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 20),
              Text(errorMessage!, style: const TextStyle(color: Colors.white, fontSize: 24)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchMessages,
                child: const Text('重试', style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, size: 32),
          label: const Text('返回', style: TextStyle(fontSize: 24)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        title: const Text(
          '语音留言',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 32),
            onPressed: _fetchMessages,
          ),
        ],
      ),
      body: messages.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.voicemail, color: Colors.grey, size: 64),
                  SizedBox(height: 20),
                  Text('暂无语音留言', style: TextStyle(color: Colors.white, fontSize: 24)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isCurrentPlaying = playingIndex == index;

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: msg['isPlayed'] == true ? Colors.grey[800] : Colors.blue[900],
                    borderRadius: BorderRadius.circular(16),
                    border: msg['isPlayed'] == true
                        ? null
                        : Border.all(color: Colors.blue, width: 2),
                  ),
                  child: Row(
                    children: [
                      // 播放按钮
                      ElevatedButton(
                        onPressed: () => _togglePlay(index),
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(20),
                          backgroundColor: isCurrentPlaying ? Colors.orange : Colors.blue,
                        ),
                        child: Icon(
                          isCurrentPlaying ? Icons.pause : Icons.play_arrow,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 20),

                      // 留言信息
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${msg['from'] ?? '未知'} 的留言',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              msg['time'] ?? msg['createTime'] ?? '',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '时长: ${msg['duration'] ?? '0:00'}',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 未读标记
                      if (msg['isPlayed'] != true)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
