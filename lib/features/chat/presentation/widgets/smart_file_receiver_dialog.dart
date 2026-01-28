import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/enums/file_action.dart';
import 'package:tadween/core/enums/file_type.dart' as app;
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/billing/data/repositories/billing_repository.dart';
import 'package:tadween/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:tadween/features/billing/presentation/pages/pdf_screen.dart';
import 'package:tadween/features/chat/data/models/room_messages_response.dart';
import 'package:tadween/features/document/presentation/widgets/generic_file_viewer_dialog.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class SmartFileReceiverDialog extends StatefulWidget {
  final MessageFile file;

  const SmartFileReceiverDialog({required this.file, super.key});

  @override
  State<SmartFileReceiverDialog> createState() =>
      _SmartFileReceiverDialogState();
}

class _SmartFileReceiverDialogState extends State<SmartFileReceiverDialog> {
  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  void _startDownload() {
    final token = sl<LoginInfoCubit>().user?.accessToken;
    context.read<ReadFileCubit>().readClientFile(
      ReadClientFileParams(
        id: widget.file.fileId.toInt(),
        type: FileAction.view,
        originalFileName: widget.file.fileName,
        xT: token,
        method: 'M',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReadFileCubit, ReadFileState>(
      listener: (context, state) {
        if (state is ReadFileSuccess && state.action == FileAction.view) {
          if (state.data.fileType == app.FileType.pdf) {
            appNavigator.pop();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => PDFScreen(
                      localPath: state.data.filePath,
                      title: state.data.fileName ?? 'PDF Document',
                    ),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        if (state is ReadFileSuccess && state.action == FileAction.view) {
          // If PDF, listener handles it. If not PDF, show Generic Viewer.
          if (state.data.fileType != app.FileType.pdf) {
            return GenericFileViewerDialog(
              filePath: state.data.filePath,
              fileName: state.data.fileName ?? widget.file.fileName ?? 'File',
              fileType: state.data.fileType,
            );
          }
          return const SizedBox.shrink(); // Listener handles PDF
        } else if (state is ReadFileError) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                      if (state.message != LocaleKeys.file_not_found.tr()) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            _startDownload();
                          },
                          child: Text(LocaleKeys.retry.tr()),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );
        }
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator.adaptive(),
                const SizedBox(height: 16),
                Text(
                  "Loading...",
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
