import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/features/document/data/models/all_folders_response.dart';
import 'package:maksab/features/document/presentation/cubit/document_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class RenameFolderDialog extends StatelessWidget {
  final FolderData folder;

  const RenameFolderDialog({super.key, required this.folder});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: folder.folderName);
    return AlertDialog(
      title: Text(LocaleKeys.rename_folder.tr(), style: TextStyles.bold18),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(hintText: LocaleKeys.folder_name.tr()),
      ),
      actions: [
        TextButton(
          onPressed: () => appNavigator.pop(),
          child: Text(LocaleKeys.cancel.tr(), style: TextStyles.regular16),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.trim().isNotEmpty) {
              context.read<DocumentCubit>().updateFolder(
                folderId: folder.folderId.toInt(),
                folderName: controller.text.trim(),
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
