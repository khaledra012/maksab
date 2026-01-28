import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecorderWidget extends StatefulWidget {
  final Function(String path) onStop;
  final VoidCallback onCancel;

  const VoiceRecorderWidget({
    super.key,
    required this.onStop,
    required this.onCancel,
  });

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget>
    with SingleTickerProviderStateMixin {
  late AudioRecorder _audioRecorder;
  bool isRecording = false;
  Timer? _timer;
  int _recordDuration = 0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _startRecording();
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path =
            '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );

        if (mounted) {
          setState(() {
            isRecording = true;
            _recordDuration = 0;
          });
        }

        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) {
            setState(() {
              _recordDuration++;
            });
          }
        });
      } else {
        widget.onCancel();
      }
    } catch (e) {
      debugPrint("Error starting recording: $e");
      widget.onCancel();
    }
  }

  Future<void> _stopRecording({bool cancel = false}) async {
    _timer?.cancel();
    _animationController.stop();
    final path = await _audioRecorder.stop();

    if (cancel) {
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
      widget.onCancel();
    } else {
      if (path != null) {
        widget.onStop(path);
      } else {
        widget.onCancel();
      }
    }

    if (mounted) {
      setState(() {
        isRecording = false;
      });
    }
  }

  String _formatDuration(int duration) {
    final minutes = (duration ~/ 60).toString().padLeft(2, '0');
    final seconds = (duration % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Delete Button
          IconButton(
            onPressed: () => _stopRecording(cancel: true),
            icon: const Icon(Icons.delete, color: Colors.grey),
          ),
          const SizedBox(width: 8),

          // Recording Indicator (Red Dot)
          FadeTransition(
            opacity: _animationController,
            child: const Icon(
              Icons.fiber_manual_record,
              color: Colors.red,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Timer
          Text(
            _formatDuration(_recordDuration),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),

          // Slide to cancel text (Placeholder for now, simplified to buttons)
          const Spacer(),

          // Send Button
          GestureDetector(
            onTap: () => _stopRecording(cancel: false),
            child: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
