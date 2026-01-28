import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/manual_reports/presentation/widgets/folders_header_widget.dart';
import 'package:tadween/features/manual_reports/presentation/widgets/folders_tree_widget.dart';

class ManualReportsDrawer extends StatelessWidget {
  const ManualReportsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300.w,
      child: BlocBuilder<DocumentCubit, DocumentState>(
        builder: (context, state) {
          return Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 16.h),
              const FoldersHeaderWidget(),
              if (state is DocumentFoldersLoaded)
                Expanded(
                  child: FoldersTreeWidget(
                    folders: state.folders,
                    selectedFolder: state.selectedFolder,
                  ),
                )
              else
                const Expanded(child: Center(child: SpinnerLoading())),
            ],
          );
        },
      ),
    );
  }
}
