// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/widgets/toast.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_app_bar.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_emoji_picker.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_helpers.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_input_area.dart';
import 'package:maksab/features/chat/presentation/widgets/message_bubble_widgets.dart';
import 'package:maksab/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:maksab/features/chat/presentation/widgets/room_info_sheet.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:image_picker/image_picker.dart';
import 'package:maksab/features/chat/presentation/widgets/skeletons/conversation_list_skeleton.dart';

class ConversationScreen extends StatefulWidget {
  final int roomId;
  final String roomName;
  const ConversationScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<String> _selectedFiles = [];
  bool _isSending = false;

  bool _isSelectionMode = false;
  final Set<int> _selectedMessageIds = {};
  MessageResult? _replyingTo;
  int _initialUnreadCount = 0;

  bool _showEmoji = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final room = context.read<ChatCubit>().getRoom(widget.roomId);
      _initialUnreadCount = room?.unreadCount ?? 0;

      context.read<ChatCubit>().loadRoomMessages(
        roomId: widget.roomId,
        refresh: true,
      );
      context.read<ChatCubit>().getPinnedMessages(roomId: widget.roomId);
      _markAsRead(); // Mark as read on entry
    });

    _messageController.addListener(_onTextChanged);

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() {
          _showEmoji = false;
        });
      }
    });

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ChatCubit>().loadRoomMessages(
        roomId: widget.roomId,
        refresh: true,
      );
    }
  }

  Timer? _typingTimer;
  bool _isCurrentlyTyping = false;
  void _onTextChanged() {
    final text = _messageController.text;
    if (text.isNotEmpty) {
      if (!_isCurrentlyTyping) {
        _isCurrentlyTyping = true;
        context.read<ChatCubit>().sendTyping(
          roomId: widget.roomId,
          isTyping: true,
        );
      }

      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          _isCurrentlyTyping = false;
          context.read<ChatCubit>().sendTyping(
            roomId: widget.roomId,
            isTyping: false,
          );
        }
      });
    } else if (_isCurrentlyTyping) {
      _typingTimer?.cancel();
      _isCurrentlyTyping = false;
      context.read<ChatCubit>().sendTyping(
        roomId: widget.roomId,
        isTyping: false,
      );
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ... (rest of methods)

  void _markAsRead() {
    context.read<ChatCubit>().markRoomAsRead(widget.roomId);
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedMessageIds.clear();
      }
    });
  }

  void _toggleMessageSelection(int messageId) {
    if (_isSelectionMode) {
      setState(() {
        if (_selectedMessageIds.contains(messageId)) {
          _selectedMessageIds.remove(messageId);
          if (_selectedMessageIds.isEmpty) {
            _isSelectionMode = false;
          }
        } else {
          _selectedMessageIds.add(messageId);
        }
      });
    }
  }

  void _deleteSelectedMessages() {
    if (_selectedMessageIds.isNotEmpty) {
      context.read<ChatCubit>().deleteMessages(
        messageIds: _selectedMessageIds.toList(),
      );
      _toggleSelectionMode();
    }
  }

  void _setReplyTo(MessageResult message) {
    setState(() {
      _replyingTo = message;
    });
  }

  void _clearReply() {
    setState(() {
      _replyingTo = null;
    });
  }

  void _scrollToMessage(int messageId) {
    final state = context.read<ChatCubit>().state;
    if (state is ChatMessagesLoaded) {
      final index = state.messages.indexWhere((m) => m.messageId == messageId);
      if (index != -1) {
        double offset = index * 88.0; // refined estimate
        if (offset > _scrollController.position.maxScrollExtent) {
          offset = _scrollController.position.maxScrollExtent;
        }
        _scrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        showToast(message: LocaleKeys.message_not_found.tr());
      }
    }
  }

  void _showContextMenu(
    BuildContext context,
    Offset position,
    MessageResult message,
  ) {
    final isPinned = message.isPinned ?? false;
    final isDeleted = message.isDeleted == true;
    final currentUser = context.read<LoginInfoCubit>().user;
    final isMyMessage =
        (currentUser != null &&
            message.messageSender?.userName == currentUser.name) ||
        (currentUser != null &&
            message.messageSender?.userId == currentUser.id);

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: [
        if (!isDeleted)
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.reply, size: 18),
                const SizedBox(width: 8),
                Text(LocaleKeys.reply.tr()),
              ],
            ),
            onTap: () => _setReplyTo(message),
          ),
        if (!isDeleted)
          PopupMenuItem(
            child: Row(
              children: [
                Icon(
                  isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(isPinned ? LocaleKeys.unpin.tr() : LocaleKeys.pin.tr()),
              ],
            ),
            onTap: () {
              context.read<ChatCubit>().togglePinMessage(
                messageId: message.messageId.toInt(),
                roomId: widget.roomId,
              );
            },
          ),
        if (!isDeleted)
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.copy, size: 18),
                const SizedBox(width: 8),
                Text(LocaleKeys.copy.tr()),
              ],
            ),
            onTap: () => _copyMessage(message.messageContent),
          ),
        if (isMyMessage)
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.delete, size: 18, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.delete.tr(),
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
            onTap: () => _deleteMessage(message.messageId.toInt()),
          ),
        PopupMenuItem(
          child: Row(
            children: [
              const Icon(Icons.check_circle, size: 18),
              const SizedBox(width: 8),
              Text(LocaleKeys.select.tr()),
            ],
          ),
          onTap: () {
            setState(() {
              _isSelectionMode = true;
              _selectedMessageIds.add(message.messageId.toInt());
            });
          },
        ),
      ],
    );
  }

  void _copyMessage(String? content) {
    if (content != null && content.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: content));
      showSucessToast(LocaleKeys.message_copied.tr());
    }
  }

  void _scrollToBottom({bool animate = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final position = 0.0;
        if (animate) {
          _scrollController.animateTo(
            position,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(position);
        }
      }
    });
  }

  Future<void> _pickFiles() async {
    _showAttachmentOptions();
  }

  Future<void> _pickDocument() async {
    final result = await file_picker.FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: file_picker.FileType.any,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedFiles.addAll(
          result.files.map((f) => f.path ?? '').where((p) => p.isNotEmpty),
        );
      });
    }
  }

  Future<void> _pickMedia(ImageSource source) async {
    final picker = ImagePicker();
    if (source == ImageSource.gallery) {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedFiles.addAll(images.map((f) => f.path));
        });
      }
    } else {
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedFiles.add(image.path);
        });
      }
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: Text(LocaleKeys.auth_camera.tr()),
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image),
                  title: Text(LocaleKeys.auth_gallery.tr()),
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.insert_drive_file),
                  title: Text(LocaleKeys.auth_document.tr()),
                  onTap: () {
                    Navigator.pop(context);
                    _pickDocument();
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _removeFile(int index) {
    setState(() {
      if (index >= 0 && index < _selectedFiles.length) {
        _selectedFiles.removeAt(index);
      }
    });
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty && _selectedFiles.isEmpty) return;
    setState(() {
      _isSending = true;
    });
    final cubit = context.read<ChatCubit>();
    final replyId = _replyingTo?.messageId.toString();
    final hasText = message.isNotEmpty;
    final hasFiles = _selectedFiles.isNotEmpty;

    if (hasFiles && hasText) {
      cubit.sendMixedMessage(
        roomId: widget.roomId,
        content: message,
        tempId: DateTime.now().millisecondsSinceEpoch.toString(),
        totalFiles: _selectedFiles.length,
        filePaths: List.from(_selectedFiles),
        replyId: replyId,
      );
    } else if (hasFiles) {
      cubit.sendFileMessage(
        roomId: widget.roomId,
        tempId: DateTime.now().millisecondsSinceEpoch.toString(),
        totalFiles: _selectedFiles.length,
        filePaths: List.from(_selectedFiles),
        replyId: replyId,
      );
    } else {
      cubit.sendTextMessage(
        roomId: widget.roomId,
        content: message,
        replyId: replyId,
      );
    }

    setState(() {
      _messageController.clear();
      _selectedFiles.clear();
      _replyingTo = null;
      _isSending = false;
    });
    _scrollToBottom(animate: true);
  }

  void _deleteMessage(int messageId) {
    context.read<ChatCubit>().deleteMessages(messageIds: [messageId]);
  }

  void _sendVoiceMessage(String path) {
    // Basic check for file existence
    if (path.isEmpty) return;

    context.read<ChatCubit>().sendFileMessage(
      roomId: widget.roomId,
      tempId: DateTime.now().millisecondsSinceEpoch.toString(),
      totalFiles: 1,
      filePaths: [path],
    );
    _scrollToBottom(animate: true);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select((LoginInfoCubit c) => c.user);
    return BlocProvider(
      create: (context) => sl<ReadFileCubit>(),
      child: BlocListener<ReadFileCubit, ReadFileState>(
        listener: (context, state) {
          // if (state is ReadFileSuccess) {
          //   if (state.action == FileAction.view) {
          //     if (state.data.fileType == app.FileType.pdf) {
          //       appNavigator.push(
          //         screen: PDFScreen(
          //           localPath: state.data.filePath,
          //           title: state.data.fileName ?? 'PDF Document',
          //         ),
          //       );
          //     } else {
          //       showDialog(
          //         context: context,
          //         barrierDismissible: true,
          //         builder:
          //             (_) => GenericFileViewerDialog(
          //               filePath: state.data.filePath,
          //               fileName: state.data.fileName ?? 'File',
          //               fileType: state.data.fileType,
          //             ),
          //       );
          //     }
          //   }
          // } else if (state is ReadFileError) {
          //   showErorrToast(state.message);
          // }
        },
        child: BlocProvider<ChatCubit>.value(
          value: context.read<ChatCubit>(),
          child: Scaffold(
            resizeToAvoidBottomInset: !_showEmoji,
            appBar: ConversationAppBar(
              roomId: widget.roomId,
              roomName: widget.roomName,
              isSelectionMode: _isSelectionMode,
              selectedCount: _selectedMessageIds.length,
              onToggleSelectionMode: _toggleSelectionMode,
              onDeleteSelected: _deleteSelectedMessages,
              onShowRoomInfo: _showRoomInfo,
              onShowPinnedMessages: _showPinnedMessages,
            ),
            body: Column(
              children: [
                Expanded(
                  child: BlocConsumer<ChatCubit, ChatState>(
                    buildWhen:
                        (previous, current) =>
                            current is ChatMessagesLoading ||
                            current is ChatMessagesLoaded ||
                            current is ChatError,
                    listener: (context, state) {
                      if (state is ChatMessagesLoaded &&
                          state.roomId == widget.roomId) {
                        _markAsRead();

                        // Scroll logic: If there are unread messages, scroll to the first unread (oldest unread).
                        // In a reversed list, index 0 is the newest.
                        // If unreadCount is 10, messages at index 0..9 are unread.
                        // The "first unread" is at index 9.
                        final unreadCount = _initialUnreadCount;

                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (_scrollController.hasClients) {
                            if (unreadCount > 0 &&
                                unreadCount <= state.messages.length) {
                              // Reset initial unread count after first scroll to avoid re-scrolling on updates
                              _initialUnreadCount = 0;

                              double offset =
                                  (unreadCount - 1) *
                                  80.0; // Rough estimate of message height
                              if (offset >
                                  _scrollController.position.maxScrollExtent) {
                                offset =
                                    _scrollController.position.maxScrollExtent;
                              }
                              _scrollController.jumpTo(offset);
                            } else {
                              _scrollToBottom();
                            }
                          }
                        });
                      }
                    },
                    builder: (context, state) {
                      if (state is ChatMessagesLoading &&
                          state.roomId == widget.roomId) {
                        return const ConversationListSkeleton();
                      }
                      if (state is ChatError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(state.message, textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  context.read<ChatCubit>().loadRoomMessages(
                                    roomId: widget.roomId,
                                    refresh: true,
                                  );
                                },
                                child: Text(LocaleKeys.retry.tr()),
                              ),
                            ],
                          ),
                        );
                      }
                      if (state is ChatMessagesLoaded &&
                          state.roomId == widget.roomId) {
                        if (state.messages.isEmpty) {
                          return Center(
                            child: Text(LocaleKeys.no_messages.tr()),
                          );
                        }
                        return ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: state.messages.length,
                          itemBuilder: (context, index) {
                            final message = state.messages[index];
                            final senderName = message.messageSender?.userName;
                            final isOptimistic = message.messageId.toInt() < 0;
                            final isMyMessage =
                                isOptimistic ||
                                (currentUser != null &&
                                    senderName == currentUser.name);
                            final messageDate = message.messageCreatedAt;
                            final nextMessage =
                                index + 1 < state.messages.length
                                    ? state.messages[index + 1]
                                    : null;

                            bool showDateDivider = false;
                            if (index == state.messages.length - 1) {
                              showDateDivider = true;
                            } else if (nextMessage != null) {
                              showDateDivider = _shouldShowDateDivider(
                                nextMessage.messageCreatedAt,
                                messageDate ?? DateTime.now(),
                              );
                            }

                            return Column(
                              children: [
                                if (showDateDivider)
                                  PremiumDateDivider(
                                    date: _formatDate(
                                      messageDate ?? DateTime.now(),
                                    ),
                                  ),
                                if (showDateDivider) const SizedBox(height: 12),
                                Align(
                                  alignment:
                                      isMyMessage
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width,
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      curve: Curves.easeOut,
                                      child:
                                          isMyMessage
                                              ? SentMessageWidget(
                                                key: ValueKey(
                                                  message.messageId,
                                                ),
                                                message: message,
                                                isSelectionMode:
                                                    _isSelectionMode,
                                                isSelected: _selectedMessageIds
                                                    .contains(
                                                      message.messageId.toInt(),
                                                    ),
                                                onTap:
                                                    _isSelectionMode
                                                        ? () =>
                                                            _toggleMessageSelection(
                                                              message.messageId
                                                                  .toInt(),
                                                            )
                                                        : null,
                                                onShowContextMenu:
                                                    (pos) => _showContextMenu(
                                                      context,
                                                      pos,
                                                      message,
                                                    ),
                                              )
                                              : ReceivedMessageWidget(
                                                key: ValueKey(
                                                  message.messageId,
                                                ),
                                                message: message,
                                                isSelectionMode:
                                                    _isSelectionMode,
                                                isSelected: _selectedMessageIds
                                                    .contains(
                                                      message.messageId.toInt(),
                                                    ),
                                                onTap:
                                                    _isSelectionMode
                                                        ? () =>
                                                            _toggleMessageSelection(
                                                              message.messageId
                                                                  .toInt(),
                                                            )
                                                        : null,
                                                onShowContextMenu:
                                                    (pos) => _showContextMenu(
                                                      context,
                                                      pos,
                                                      message,
                                                    ),
                                              ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            );
                          },
                        );
                      }
                      return Center(child: Text(LocaleKeys.no_messages.tr()));
                    },
                  ),
                ),
                if (_replyingTo != null)
                  PremiumReplyPreview(
                    onClear: _clearReply,
                    senderName: _replyingTo!.messageSender?.userName,
                    content: _replyingTo!.messageContent,
                  ),
                ConversationInputArea(
                  messageController: _messageController,
                  focusNode: _focusNode,
                  showEmoji: _showEmoji,
                  isSending: _isSending,
                  selectedFiles: _selectedFiles,
                  onPickFiles: _pickFiles,
                  onToggleEmoji: () {
                    setState(() {
                      _showEmoji = !_showEmoji;
                      if (_showEmoji) {
                        _focusNode.unfocus();
                      } else {
                        _focusNode.requestFocus();
                      }
                    });
                  },
                  onSendMessage: _sendMessage,
                  onRemoveFile: _removeFile,
                  onVoiceRecorded: _sendVoiceMessage,
                ),
                if (_showEmoji)
                  ConversationEmojiPicker(controller: _messageController),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRoomInfo() {
    final room = context.read<ChatCubit>().getRoom(widget.roomId);
    if (room == null) return;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return RoomInfoSheet(room: room);
      },
    );
  }

  void _showPinnedMessages() {
    context.read<ChatCubit>().getPinnedMessages(roomId: widget.roomId);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            height: MediaQuery.of(context).size.height * 0.6,
            width: MediaQuery.of(context).size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.pinned_messages.tr(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: BlocBuilder<ChatCubit, ChatState>(
                    buildWhen:
                        (previous, current) =>
                            current is ChatPinnedMessagesLoaded &&
                            current.roomId == widget.roomId,
                    builder: (context, state) {
                      if (state is ChatPinnedMessagesLoaded) {
                        if (state.pinnedMessages.isEmpty) {
                          return Center(
                            child: Text(LocaleKeys.no_pinned_messages.tr()),
                          );
                        }
                        return ListView.builder(
                          itemCount: state.pinnedMessages.length,
                          itemBuilder: (context, index) {
                            final message = state.pinnedMessages[index];
                            final isDeleted = message.isDeleted == true;
                            final content =
                                isDeleted
                                    ? LocaleKeys.message_deleted.tr()
                                    : (message.messageContent == null ||
                                        message.messageContent!.isEmpty)
                                    ? LocaleKeys.attachment.tr()
                                    : message.messageContent!;
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.greyDark),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                leading: const Icon(
                                  Icons.push_pin,
                                  color: AppColors.orange,
                                ),
                                title: Text(
                                  content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Row(
                                  spacing: 2,
                                  children: [
                                    const Icon(Icons.timer_outlined, size: 14),
                                    Text(
                                      _formatDate(
                                        message.messageCreatedAt ??
                                            DateTime.now(),
                                      ),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                trailing: GestureDetector(
                                  onTap: () {
                                    context.read<ChatCubit>().togglePinMessage(
                                      messageId: message.messageId.toInt(),
                                      roomId: widget.roomId,
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.red,
                                    ),
                                    child: const Icon(
                                      Icons.delete,
                                      size: 20,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  appNavigator.pop();
                                  _scrollToMessage(message.messageId.toInt());
                                },
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _shouldShowDateDivider(DateTime? previousDate, DateTime currentDate) {
    if (previousDate == null) return true;
    final prev = DateTime(
      previousDate.year,
      previousDate.month,
      previousDate.day,
    );
    final curr = DateTime(currentDate.year, currentDate.month, currentDate.day);
    return prev != curr;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(date.year, date.month, date.day);
    if (messageDay == today) {
      return LocaleKeys.today.tr().toUpperCase();
    } else if (messageDay == today.subtract(const Duration(days: 1))) {
      return LocaleKeys.yesterday.tr().toUpperCase();
    } else {
      return DateFormat(
        'EEEE, MMM d',
        context.locale.toString(),
      ).format(date).toUpperCase();
    }
  }
}
