import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({super.key});

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  // 后端 API 地址（通过网关访问）
  static const String apiBaseUrl = 'http://localhost:8080'; // Gateway 地址
  
  List<Map<String, dynamic>> photos = [];
  bool isLoading = true;
  String? errorMessage;

  int currentIndex = 0;
  bool isPlaying = true;
  
  // 语音识别
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _fetchPhotos();
  }

  // 从后端获取照片列表
  Future<void> _fetchPhotos() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/album/photos'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          photos = List<Map<String, dynamic>>.from(data['data'] ?? []);
          isLoading = false;
        });
        if (photos.isNotEmpty) {
          _startAutoPlay();
        }
      } else {
        setState(() {
          errorMessage = '获取照片失败: ${response.statusCode}';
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

  // 初始化语音识别
  void _initSpeech() async {
    await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' && _isListening) {
          _startListening();
        }
      },
      onError: (error) {
        debugPrint('语音识别错误: $error');
        if (_isListening) {
          _startListening();
        }
      },
    );
    _startListening();
  }

  // 开始监听语音
  void _startListening() async {
    if (!_speech.isAvailable) return;
    
    setState(() {
      _isListening = true;
    });
    
    await _speech.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'zh_CN',
    );
  }

  // 处理语音识别结果
  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    
    if (result.finalResult) {
      _handleVoiceCommand(_lastWords);
    }
  }

  // 处理语音指令
  void _handleVoiceCommand(String command) {
    command = command.toLowerCase().replaceAll(' ', '');
    
    debugPrint('识别到指令: $command');
    
    if (photos.isEmpty) return;
    
    // 下一张
    if (command.contains('下一张') || 
        command.contains('下一个') || 
        command.contains('往后') ||
        command.contains('next')) {
      _nextPhoto();
      _showVoiceFeedback('下一张');
    }
    // 上一张
    else if (command.contains('上一张') || 
             command.contains('上一个') || 
             command.contains('往前') ||
             command.contains('previous') ||
             command.contains('back')) {
      _previousPhoto();
      _showVoiceFeedback('上一张');
    }
    // 暂停
    else if (command.contains('暂停') || 
             command.contains('stop') ||
             command.contains('pause')) {
      if (isPlaying) {
        setState(() {
          isPlaying = false;
        });
        _showVoiceFeedback('已暂停');
      }
    }
    // 播放 / 继续
    else if (command.contains('播放') || 
             command.contains('继续') ||
             command.contains('开始') ||
             command.contains('play')) {
      if (!isPlaying) {
        setState(() {
          isPlaying = true;
        });
        _startAutoPlay();
        _showVoiceFeedback('开始播放');
      }
    }
    // 刷新
    else if (command.contains('刷新') ||
             command.contains('更新') ||
             command.contains('reload')) {
      _fetchPhotos();
      _showVoiceFeedback('刷新照片');
    }
    
    // 继续监听
    _startListening();
  }

  // 显示语音反馈
  void _showVoiceFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 24),
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.black87,
      ),
    );
  }

  void _startAutoPlay() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && isPlaying && photos.isNotEmpty) {
        setState(() {
          currentIndex = (currentIndex + 1) % photos.length;
        });
        _startAutoPlay();
      }
    });
  }

  void _nextPhoto() {
    if (photos.isEmpty) return;
    setState(() {
      currentIndex = (currentIndex + 1) % photos.length;
    });
  }

  void _previousPhoto() {
    if (photos.isEmpty) return;
    setState(() {
      currentIndex = (currentIndex - 1 + photos.length) % photos.length;
    });
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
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
              Text('加载照片中...', style: TextStyle(color: Colors.white, fontSize: 24)),
            ],
          ),
        ),
      );
    }

    // 错误
    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 20),
              Text(errorMessage!, style: const TextStyle(color: Colors.white, fontSize: 24)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchPhotos,
                child: const Text('重试', style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
        ),
      );
    }

    // 无照片
    if (photos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.photo_library_outlined, color: Colors.grey, size: 64),
              const SizedBox(height: 20),
              const Text('暂无照片', style: TextStyle(color: Colors.white, fontSize: 24)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchPhotos,
                child: const Text('刷新', style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
        ),
      );
    }

    final currentPhoto = photos[currentIndex];
    final imageUrl = currentPhoto['url'] ?? currentPhoto['imageUrl'] ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          setState(() {
            isPlaying = !isPlaying;
          });
          if (isPlaying) _startAutoPlay();
        },
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! > 0) {
            _previousPhoto();
          } else {
            _nextPhoto();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 照片显示
            Image.network(
              imageUrl,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, color: Colors.grey, size: 64),
                      SizedBox(height: 10),
                      Text('图片加载失败', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),

            // 返回按钮
            Positioned(
              top: 40,
              left: 20,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 32),
                label: const Text('返回', style: TextStyle(fontSize: 24)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),

            // 语音状态指示器
            Positioned(
              top: 40,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _isListening ? Colors.green.withOpacity(0.8) : Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isListening ? Icons.mic : Icons.mic_off,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isListening ? '语音控制中' : '语音关闭',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),

            // 照片信息
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${currentIndex + 1} / ${photos.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 24),
                      ),
                      if (currentPhoto['uploader'] != null)
                        Text(
                          '上传者: ${currentPhoto['uploader']}',
                          style: const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      if (currentPhoto['uploadTime'] != null)
                        Text(
                          currentPhoto['uploadTime'].toString().substring(0, 10),
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // 暂停提示
            if (!isPlaying)
              const Center(
                child: Icon(
                  Icons.pause_circle_outline,
                  size: 100,
                  color: Colors.white70,
                ),
              ),

            // 语音指令提示
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '说"下一张"、"上一张"、"暂停"、"播放"、"刷新"',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
