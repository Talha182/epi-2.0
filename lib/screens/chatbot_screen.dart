import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'chat/chat_bubble.dart';
import 'chat/chat_model.dart';

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // Voice recording related
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  String? _recordingPath;
  Duration _recordingDuration = Duration.zero;

  Future<void> _configureAudioPlayer() async {
    await _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    await _audioPlayer.setAudioContext(AudioContext(
      android: AudioContextAndroid(
        isSpeakerphoneOn: true,
        stayAwake: false,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
      ),
    ));
  }

  @override
  void initState() {
    super.initState();
    _configureAudioPlayer();
    _requestPermissions();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
  }

  Future<void> _sendMessage(String message) async {
    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isMe: true,
        sender: "Me",
        time: _formatTime(DateTime.now()),
        avatarUrl: "assets/images/default_avatar.png",
      ));
      _isLoading = true;
    });
    _messageController.clear();

    try {
      final response = await http.post(
        Uri.parse('https://viztribe.com/chatbot/query'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'query': message}),
      );

      final responseBody = json.decode(response.body);
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: responseBody['answer'] ?? 'No response',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        ));
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: 'Error: ${e.toString()}',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        ));
      });
    }
  }

  Future<void> _sendVoiceMessage(String audioPath) async {
    setState(() {
      _messages.add(ChatMessage(
        text: "🎵 Voice message",
        isMe: true,
        sender: "Me",
        time: _formatTime(DateTime.now()),
        avatarUrl: "assets/images/default_avatar.png",
        isVoiceMessage: true,
        audioPath: audioPath,
      ));
      _isLoading = true;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://viztribe.com/chatbot/voice_query'),
      );

      request.files.add(await http.MultipartFile.fromPath('audio', audioPath));
      request.fields['return_voice'] = 'true';

      final response = await request.send();
      final responseBody = json.decode(await response.stream.bytesToString());

      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isLoading = false;

        // Add bot response
        final botMessage = ChatMessage(
          text: responseBody['answer'] ?? 'No response',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        );

        // If voice response is available, save it and add to message
        if (responseBody['audio_response'] != null) {
          _saveVoiceResponse(responseBody['audio_response'], botMessage);
        } else {
          _messages.add(botMessage);
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: 'Voice Error: ${e.toString()}',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        ));
      });
    }
  }

  Future<void> _saveVoiceResponse(String base64Audio, ChatMessage message) async {
    try {
      final bytes = base64Decode(base64Audio);
      final directory = await getTemporaryDirectory();
      final audioPath = '${directory.path}/response_${DateTime.now().millisecondsSinceEpoch}.mp3';

      final file = File(audioPath);
      await file.writeAsBytes(bytes);

      final voiceMessage = ChatMessage(
        text: message.text,
        isMe: false,
        sender: "Mithu",
        time: message.time,
        avatarUrl: "assets/images/app-bird.png",
        isVoiceMessage: true,
        audioPath: audioPath,
      );

      setState(() {
        _messages.add(voiceMessage);
      });
    } catch (e) {
      setState(() {
        _messages.add(message);
      });
    }
  }

  Future<void> _startRecording() async {
    try {
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.wav),
        path: path,
      );

      setState(() {
        _isRecording = true;
        _recordingPath = path;
        _recordingDuration = Duration.zero;
      });

      _startDurationTimer();
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });

      if (_recordingPath != null && _recordingDuration.inSeconds > 0) {
        await _sendVoiceMessage(_recordingPath!);
      }
    } catch (e) {
      print('Error stopping recording: $e');
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _startDurationTimer() {
    Future.doWhile(() async {
      await Future.delayed(Duration(milliseconds: 100));
      if (_isRecording) {
        setState(() {
          _recordingDuration = _recordingDuration + Duration(milliseconds: 100);
        });
        return true;
      }
      return false;
    });
  }

  Future<void> _playAudio(String audioPath) async {
    try {
      final file = File(audioPath);
      if (!await file.exists()) {
        print('Error: Audio file does not exist at $audioPath');
        setState(() => _isPlaying = false);
        return;
      }
      print('Playing file: $audioPath, size: ${await file.length()} bytes');
      await _audioPlayer.setSource(DeviceFileSource(audioPath));
      await _audioPlayer.resume();
      setState(() => _isPlaying = true);
      _audioPlayer.onPlayerStateChanged.listen((state) {
        print('Player state: $state');
        if (state == PlayerState.completed) {
          setState(() => _isPlaying = false);
        }
      });
    } catch (e) {
      print('Playback error: $e');
      setState(() => _isPlaying = false);
    }
  }

  String _formatTime(DateTime time) {
    return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    final containerHeight = screenHeight * 0.75;
    final imageSize = screenWidth * 0.5;
    final imageOffset = imageSize / 2;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Ask Mithu",
      ),
      body: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned(
                bottom: mediaQuery.padding.bottom + 10,
                left: screenWidth * 0.05,
                right: screenWidth * 0.05,
                child: Container(
                  height: containerHeight,
                  width: screenWidth,
                  decoration: BoxDecoration(
                    color: ColorSys.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      // Chat messages
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: imageOffset + 12,
                          ),
                          child: ListView.builder(
                            reverse: true,
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[_messages.length - 1 - index];
                              return _buildMessageBubble(message);
                            },
                          ),
                        ),
                      ),

                      // Typing Indicator
                      if (_isLoading)
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _buildTypingIndicator(),
                          ),
                        ),

                      // Recording Indicator
                      if (_isRecording)
                        _buildRecordingIndicator(),

                      // Message Input
                      _buildMessageInput(context),
                    ],
                  ),
                ),
              ),
              // Overlapping Image
              Positioned(
                left: 0,
                right: 0,
                bottom: containerHeight - imageOffset,
                child: Container(
                  width: imageSize,
                  height: imageSize,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/mithu-bot.png"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return ChatBubble(
      message: message,
      onPlayAudio: message.audioPath != null ? () => _playAudio(message.audioPath!) : null,
    ).animate(
      effects: [
        FadeEffect(
          duration: Duration(milliseconds: 300),
          begin: 0.0,
          end: 1.0,
        ),
        SlideEffect(
          begin: Offset(message.isMe ? 0.2 : -0.2, 0),
          end: Offset(0, 0),
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        ),
      ],
    );
  }

  Widget _buildRecordingIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fiber_manual_record, color: Colors.red, size: 16),
          SizedBox(width: 8),
          Text(
            "Recording: ${_formatDuration(_recordingDuration)}",
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: ColorSys.primaryLight,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            // Voice recording button
            IconButton(
              icon: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: _isRecording ? Colors.red : ColorSys.primary,
              ),
              onPressed: _isRecording ? _stopRecording : _startRecording,
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Type your text here or use voice",
                  hintStyle: TextStyle(
                    fontFamily: "UrduType",
                    fontSize: 16,
                    color: ColorSys.gray,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.send_rounded, color: ColorSys.primary),
              onPressed: () {
                if (_messageController.text.trim().isNotEmpty) {
                  _sendMessage(_messageController.text.trim());
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(0),
        SizedBox(width: 6),
        _buildDot(1),
        SizedBox(width: 6),
        _buildDot(2),
      ],
    ).animate(
      onPlay: (controller) => controller.repeat(),
      effects: [
        ScaleEffect(
          begin: Offset(0.95, 0.95),
          end: Offset(1.0, 1.0),
          duration: Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        ),
      ],
    );
  }

  Widget _buildDot(int index) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: ColorSys.primary,
        shape: BoxShape.circle,
      ),
    ).animate(
      delay: Duration(milliseconds: index * 200),
      effects: [
        ScaleEffect(
          begin: Offset(1.0, 1.0),
          end: Offset(0.5, 0.5),
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        ),
        FadeEffect(
          begin: 1.0,
          end: 0.5,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        ),
      ],
      onPlay: (controller) => controller.repeat(reverse: true),
    );
  }
}