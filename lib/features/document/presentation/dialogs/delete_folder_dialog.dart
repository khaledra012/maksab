import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class DeleteFolderDialog extends StatelessWidget {
  final FolderData folder;

  const DeleteFolderDialog({super.key, required this.folder});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.delete_folder.tr(), style: TextStyles.bold18),
      content: Text(
        '${LocaleKeys.are_you_sure_you_want_to_delete}"${folder.folderName}"?',
        style: TextStyles.regular16,
      ),
      actions: [
        TextButton(
          onPressed: () => appNavigator.pop(),
          child: Text(LocaleKeys.cancel.tr(), style: TextStyles.regular16),
        ),
        TextButton(
          onPressed: () {
            context.read<DocumentCubit>().deleteFolder(folder.folderId.toInt());
            appNavigator.pop();
          },
          child: Text(
            LocaleKeys.delete.tr(),
            style: TextStyles.regular16.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }
}
