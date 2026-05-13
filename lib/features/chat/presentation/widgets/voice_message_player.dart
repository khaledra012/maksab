// ignore_for_file: unnecessary_null_comparison

import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/enums/file_action.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:maksab/features/billing/data/repositories/billing_repository.dart';
import 'package:maksab/injection_container.dart';
import 'package:path_provider/path_provider.dart';

class VoiceMessagePlayer extends StatefulWidget {
  final String? audioUrl;
  final bool isMe;
  final num? fileId;
  final String? fileName;

  const VoiceMessagePlayer({
    super.key,
    this.audioUrl,
    required this.isMe,
    this.fileId,
    this.fileName,
  });

  @override
  State<VoiceMessagePlayer> createState() => _VoiceMessagePlayerState();
}

class _VoiceMessagePlayerState extends State<VoiceMessagePlayer> {
  final _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isInitialized = false;
  double _playbackSpeed = 1.0;
  bool _isDownloading = false;
  String? _localFilePath;
  late List<double> _waveform;

  @override
  void initState() {
    super.initState();
    _generateWaveform();
    _initAudioSession();

    if (widget.audioUrl != null && widget.audioUrl!.startsWith('http')) {
      _localFilePath = null;
      _checkLocalFile();
    } else {
      _localFilePath = widget.audioUrl;
      if (_localFilePath != null && _localFilePath!.isNotEmpty) {
        _prepareAndPlayLocalFile(_localFilePath!);
      } else {
        _checkLocalFile();
      }
    }
  }

  Future<void> _initAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (e) {
      debugPrint("Error configuring audio session: $e");
    }
  }

  Future<void> _checkLocalFile() async {
    if (widget.fileId == null) return;
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/client_file_${widget.fileId}';
      final file = File(path);
      if (await file.exists()) {
        if (mounted) {
          setState(() {
            _localFilePath = path;
          });
          _prepareAndPlayLocalFile(path);
        }
      } else if (widget.audioUrl != null &&
          widget.audioUrl!.startsWith('http')) {
        if (mounted) {
          _startDownload();
        }
      }
    } catch (e) {
      debugPrint("Error checking local file: $e");
    }
  }

  Future<void> _prepareAndPlayLocalFile(String path) async {
    try {
      if (!path.startsWith('http') && !path.split('/').last.contains('.')) {
        final file = File(path);
        if (await file.exists()) {
          final newPath = '$path.m4a';
          final newFile = File(newPath);
          if (!await newFile.exists()) {
            await file.copy(newPath);
          }
          _initAudio(newPath);
          return;
        }
      }
      _initAudio(path);
    } catch (e) {
      debugPrint("Error preparing local file: $e");
      _initAudio(path);
    }
  }

  void _generateWaveform() {
    final random = Random();
    _waveform = List.generate(35, (_) => 0.2 + random.nextDouble() * 0.8);
  }

  Future<void> _initAudio(String path) async {
    try {
      await _player.setVolume(1.0);
      if (path.startsWith('http')) {
        await _player.setUrl(path);
      } else {
        await _player.setFilePath(path);
      }

      _player.durationStream.listen((d) {
        if (mounted) setState(() => _duration = d ?? Duration.zero);
      });
      _player.positionStream.listen((p) {
        if (mounted) setState(() => _position = p);
      });
      _player.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
            if (state.processingState == ProcessingState.completed) {
              _player.seek(Duration.zero);
              _player.pause();
            }
          });
        }
      });
      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  void _togglePlaybackSpeed() {
    if (!_isInitialized) return;
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
      _player.setSpeed(_playbackSpeed);
    });
  }

  Future<void> _startDownload() async {
    if (widget.fileId == null) return;
    setState(() => _isDownloading = true);

    final token = sl<LoginInfoCubit>().user?.accessToken;
    context.read<ReadFileCubit>().readClientFile(
      ReadClientFileParams(
        id: widget.fileId!.toInt(),
        type: FileAction.view,
        originalFileName: widget.fileName,
        xT: token,
        method: 'M',
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReadFileCubit, ReadFileState>(
      listener: (context, state) {
        if (!_isDownloading) return;
        if (state is ReadFileSuccess) {
          if (state.data.filePath != null) {
            setState(() {
              _isDownloading = false;
              _localFilePath = state.data.filePath;
            });
            _prepareAndPlayLocalFile(_localFilePath!);
          }
        } else if (state is ReadFileError) {
          setState(() => _isDownloading = false);
        }
      },
      child: _buildPlayerUI(context),
    );
  }

  Widget _buildPlayerUI(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color foregroundColor;
    final Color inactiveWaveColor;
    final Color activeWaveColor;

    if (widget.isMe) {
      foregroundColor = Colors.white;
      inactiveWaveColor = Colors.white.withValues(alpha: 0.4);
      activeWaveColor = Colors.white;
    } else {
      foregroundColor = isDark ? Colors.white : Colors.black87;
      inactiveWaveColor = isDark ? Colors.grey[700]! : Colors.grey[400]!;
      activeWaveColor = isDark ? AppColors.primary : AppColors.primary;
    }

    final bool canPlay = _localFilePath != null && _isInitialized;
    final bool showDownload = _localFilePath == null && !_isDownloading;

    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Play/Pause/Download Button
          GestureDetector(
            onTap: () {
              if (showDownload) {
                _startDownload();
              } else if (canPlay) {
                if (_isPlaying) {
                  _player.pause();
                } else {
                  _player.play();
                }
              }
            },
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: widget.isMe
                    ? Colors.black.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: _isDownloading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foregroundColor,
                      ),
                    )
                  : Icon(
                      showDownload
                          ? Icons.download_rounded
                          : (_isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded),
                      size: 32,
                      color: foregroundColor,
                    ),
            ),
          ),

          const SizedBox(width: 12),

          // 2. Waveform & Info
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 38,
                  child: Row(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return GestureDetector(
                              onHorizontalDragUpdate: (details) {
                                if (canPlay) {
                                  _handleSeek(details.globalPosition, context);
                                }
                              },
                              onTapDown: (details) {
                                if (canPlay) {
                                  _handleSeek(details.globalPosition, context);
                                }
                              },
                              child: Container(
                                color: Colors.transparent,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(_waveform.length, (
                                    index,
                                  ) {
                                    final progress =
                                        _duration.inMilliseconds > 0
                                        ? _position.inMilliseconds /
                                              _duration.inMilliseconds
                                        : 0.0;
                                    final percent = index / _waveform.length;
                                    final isActive = canPlay
                                        ? percent <= progress
                                        : false;

                                    return Container(
                                      width: 3,
                                      height: 24 * _waveform[index],
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? activeWaveColor
                                            : inactiveWaveColor,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      canPlay ? _formatDuration(_position) : "00:00",
                      style: TextStyle(
                        fontSize: 12,
                        color: foregroundColor.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    if (canPlay)
                      GestureDetector(
                        onTap: _togglePlaybackSpeed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isMe
                                ? Colors.black.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_playbackSpeed.toString().replaceAll('.0', '')}x',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: foregroundColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleSeek(Offset globalPosition, BuildContext context) {
    if (!_isInitialized) return;
    final box = context.findRenderObject() as RenderBox;
    final localPosition = box.globalToLocal(globalPosition);
    final percent = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
    final seekMs = (_duration.inMilliseconds * percent).toInt();
    _player.seek(Duration(milliseconds: seekMs));
  }
}
