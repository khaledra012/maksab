import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class RenameFileDialog extends StatelessWidget {
  final FileData file;

  const RenameFileDialog({super.key, required this.file});

  // Extract filename without extension
  String _getFileNameWithoutExtension(String fullName) {
    final lastDotIndex = fullName.lastIndexOf('.');
    if (lastDotIndex > 0) {
      return fullName.substring(0, lastDotIndex);
    }
    return fullName;
  }

  // Extract file extension (with dot)
  String _getFileExtension(String fullName) {
    final lastDotIndex = fullName.lastIndexOf('.');
    if (lastDotIndex > 0 && lastDotIndex < fullName.length - 1) {
      return fullName.substring(lastDotIndex);
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final fileNameWithoutExt = _getFileNameWithoutExtension(file.originalName);
    final extension = _getFileExtension(file.originalName);
    final controller = TextEditingController(text: fileNameWithoutExt);

    return AlertDialog(
      title: Text(LocaleKeys.rename.tr(), style: TextStyles.bold18),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            decoration: InputDecoration(hintText: LocaleKeys.file_name.tr()),
            autofocus: true,
          ),
          if (extension.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Extension: $extension',
              style: TextStyles.regular12.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => appNavigator.pop(),
          child: Text(
            LocaleKeys.cancel.tr(),
            style: TextStyles.regular16.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.isNotEmpty) {
              // Backend appends extension automatically, so we must remove it if user typed it
              final trimmedText = controller.text.trim();
              String newFileName = trimmedText;

              if (extension.isNotEmpty &&
                  newFileName.toLowerCase().endsWith(extension.toLowerCase())) {
                newFileName = newFileName.substring(
                  0,
                  newFileName.length - extension.length,
                );
              }

              context.read<DocumentCubit>().updateFile(
                fileId: file.fileId,
                fileName: newFileName,
              );
              appNavigator.pop();
            }
          },
          child: Text(
            LocaleKeys.rename.tr(),
            style: TextStyles.regular16.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
