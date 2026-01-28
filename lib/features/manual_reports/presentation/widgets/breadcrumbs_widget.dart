import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';

class BreadcrumbsWidget extends StatelessWidget {
  final FolderData currentFolder;
  final List<FolderData> allFolders;

  const BreadcrumbsWidget({
    super.key,
    required this.currentFolder,
    required this.allFolders,
  });

  List<Widget> _buildBreadcrumbs(BuildContext context) {
    final breadcrumbs = <Widget>[];
    var folder = currentFolder;
    final path = <FolderData>[folder];

    while (folder.parentFolderId != null && folder.parentFolderId != 0) {
      try {
        folder = allFolders.firstWhere(
          (f) => f.folderId == folder.parentFolderId,
        );
        path.insert(0, folder);
      } catch (e) {
        break;
      }
    }

    for (var i = 0; i < path.length; i++) {
      final item = path[i];
      final isLast = i == path.length - 1;

      breadcrumbs.add(
        InkWell(
          onTap:
              isLast
                  ? null
                  : () => context.read<DocumentCubit>().selectFolder(item),
          child: Text(
            item.folderName,
            style:
                isLast
                    ? TextStyles.bold14
                    : TextStyles.regular14.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
          ),
        ),
      );

      if (!isLast) {
        breadcrumbs.add(
          Icon(
            Icons.chevron_right,
            size: 16.sp,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        );
      }
    }
    return breadcrumbs;
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: _buildBreadcrumbs(context));
  }
}
