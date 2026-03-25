import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart' as intl;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'package:maksab/features/chat/presentation/widgets/attachment_preview_list.dart';
import 'package:maksab/features/chat/presentation/widgets/voice_recorder_widget.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class ConversationInputArea extends StatefulWidget {
  final TextEditingController messageController;
  final FocusNode focusNode;
  final bool showEmoji;
  final bool isSending;
  final List<String> selectedFiles;
  final VoidCallback onPickFiles;
  final VoidCallback onToggleEmoji;
  final VoidCallback onSendMessage;
  final Function(int) onRemoveFile;
  final Function(String path) onVoiceRecorded;

  const ConversationInputArea({
    super.key,
    required this.messageController,
    required this.focusNode,
    required this.showEmoji,
    required this.isSending,
    required this.selectedFiles,
    required this.onPickFiles,
    required this.onToggleEmoji,
    required this.onSendMessage,
    required this.onRemoveFile,
    required this.onVoiceRecorded,
  });

  @override
  State<ConversationInputArea> createState() => _ConversationInputAreaState();
}

class _ConversationInputAreaState extends State<ConversationInputArea> {
  bool _isRecording = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.messageController.addListener(_onTextChanged);
    _hasText = widget.messageController.text.trim().isNotEmpty;
  }

  @override
  void dispose() {
    widget.messageController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.messageController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF1C1C1E) // Darker background for dark mode
                : Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Attachment preview list
          if (widget.selectedFiles.isNotEmpty)
            AttachmentPreviewList(
              filePaths: widget.selectedFiles,
              onRemoveFile: widget.onRemoveFile,
            ),

          if (_isRecording)
            VoiceRecorderWidget(
              onStop: (path) {
                setState(() {
                  _isRecording = false;
                });
                widget.onVoiceRecorded(path);
              },
              onCancel: () {
                setState(() {
                  _isRecording = false;
                });
              },
            )
          else
            SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextField(
                        controller: widget.messageController,
                        focusNode: widget.focusNode,
                        maxLines: 4,
                        minLines: 1,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        textDirection:
                            intl.Bidi.detectRtlDirectionality(
                                  widget.messageController.text,
                                )
                                ? ui.TextDirection.rtl
                                : ui.TextDirection.ltr,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: LocaleKeys.type_a_message.tr(),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          prefixIcon: IconButton(
                            icon: Icon(
                              widget.showEmoji
                                  ? Icons.keyboard_rounded
                                  : Icons.emoji_emotions_rounded,
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                            ),
                            onPressed: widget.onToggleEmoji,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.attach_file_rounded,
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                            ),
                            onPressed: widget.onPickFiles,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder:
                          (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                      child:
                          widget.isSending
                              ? const CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                                key: ValueKey('loading'),
                              )
                              : FloatingActionButton(
                                key: ValueKey(
                                  _hasText || widget.selectedFiles.isNotEmpty
                                      ? 'send'
                                      : 'mic',
                                ),
                                onPressed:
                                    _hasText || widget.selectedFiles.isNotEmpty
                                        ? widget.onSendMessage
                                        : () {
                                          setState(() {
                                            _isRecording = true;
                                          });
                                        },
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 2,
                                child: Icon(
                                  _hasText || widget.selectedFiles.isNotEmpty
                                      ? Icons.send_rounded
                                      : Icons.mic_rounded,
                                  size: 22,
                                  color: Colors.white,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
