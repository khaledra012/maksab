import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class CreateFolderDialog extends StatelessWidget {
  final int? parentId;

  const CreateFolderDialog({super.key, this.parentId});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return AlertDialog(
      title: Text(
        parentId == null ? LocaleKeys.create_folder.tr() : 'Create Subfolder',
        style: TextStyles.bold18,
      ),
      content: TextField(
        controller: controller,
        style: TextStyles.regular16,
        decoration: InputDecoration(hintText: LocaleKeys.folder_name.tr()),
      ),
      actions: [
        TextButton(
          onPressed: () => appNavigator.pop(),
          child: Text(LocaleKeys.cancel.tr(), style: TextStyles.regular16),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.isNotEmpty) {
              context.read<DocumentCubit>().createFolder(
                folderName: controller.text,
                parentId: parentId,
              );
              appNavigator.pop();
            }
          },
          child: Text(
            LocaleKeys.create.tr(),
            style: TextStyles.regular16.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
