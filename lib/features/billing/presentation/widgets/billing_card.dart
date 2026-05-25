import 'dart:io';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart' as picker;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/enums/client_file_type.dart';
import 'package:maksab/core/enums/file_action.dart';
import 'package:maksab/core/enums/file_type.dart' as app;
import 'package:maksab/core/widgets/toast.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/billing/data/models/billing_response.dart';
import 'package:maksab/features/billing/data/repositories/billing_repository.dart';
import 'package:maksab/features/billing/presentation/cubit/get_files/get_files_cubit.dart';
import 'package:maksab/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:maksab/features/billing/presentation/pages/pdf_screen.dart';
import 'package:maksab/features/billing/presentation/widgets/billing_file_tile.dart';
import 'package:maksab/features/document/presentation/widgets/generic_file_viewer_dialog.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class BillingCard extends StatelessWidget {
  final int contractId;
  final String contractName;
  final bool initiallyExpanded;
  final List<BillingData>? billingData;

  const BillingCard({
    super.key,
    required this.contractName,
    required this.contractId,
    required this.billingData,
    this.initiallyExpanded = false,
  });

  Future<void> _saveFileToDownloads(
    BuildContext context,
    String tempFilePath,
    String fileName,
    app.FileType fileType,
  ) async {
    try {
      final File tempFile = File(tempFilePath);
      if (!await tempFile.exists()) {
        showErorrToast(LocaleKeys.file_not_found.tr());
        return;
      }
      final Uint8List bytes = await tempFile.readAsBytes();
      picker.FileType pickerType;
      List<String>? allowedExtensions;
      switch (fileType) {
        case app.FileType.img:
          pickerType = picker.FileType.image;
          break;
        case app.FileType.pdf:
          pickerType = picker.FileType.custom;
          allowedExtensions = ['pdf'];
          break;
        case app.FileType.doc:
        case app.FileType.docx:
          pickerType = picker.FileType.custom;
          allowedExtensions = ['doc', 'docx'];
          break;
        case app.FileType.xls:
        case app.FileType.xlsx:
          pickerType = picker.FileType.custom;
          allowedExtensions = ['xls', 'xlsx'];
          break;
        case app.FileType.video:
          pickerType = picker.FileType.video;
          break;
        case app.FileType.audio:
          pickerType = picker.FileType.audio;
          break;
        case app.FileType.other:
          pickerType = picker.FileType.any;
          break;
      }

      String? outputPath = await picker.FilePicker.platform.saveFile(
        dialogTitle: 'Save File',
        fileName: fileName,
        bytes: bytes,
        type: pickerType,
        allowedExtensions: allowedExtensions,
      );

      if (outputPath == null) {
        showErorrToast(LocaleKeys.download_cancelled.tr());
        return;
      }
      showSucessToast(
        "${LocaleKeys.file_saved_successfully.tr()}: ${outputPath.split('/').last}",
      );
    } catch (e) {
      showErorrToast("${LocaleKeys.failed_to_save_file.tr()}: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (_) => sl<ReadFileCubit>(),
      child: Builder(
        builder: (context) {
          return BlocListener<ReadFileCubit, ReadFileState>(
            listener: (context, state) {
              if (state is ReadFileLoading) {
                if (state.action == FileAction.view) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                  );
                } else if (state.action == FileAction.download) {
                  showSucessToast(LocaleKeys.downloading_file.tr());
                }
              } else if (state is ReadFileSuccess) {
                if (state.action == FileAction.view) {
                  Navigator.of(context).pop();
                  if (state.data.fileType == app.FileType.pdf) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => PDFScreen(
                              localPath: state.data.filePath,
                              title:
                                  state.data.fileName ??
                                  LocaleKeys.auth_document.tr(),
                            ),
                      ),
                    );
                  } else {
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder:
                          (_) => GenericFileViewerDialog(
                            filePath: state.data.filePath,
                            fileName:
                                state.data.fileName ??
                                LocaleKeys.file_name.tr(),
                            fileType: state.data.fileType,
                          ),
                    );
                  }
                } else if (state.action == FileAction.download) {
                  _saveFileToDownloads(
                    context,
                    state.data.filePath,
                    state.data.fileName ??
                        'file_${DateTime.now().millisecondsSinceEpoch}',
                    state.data.fileType,
                  );
                }
              } else if (state is ReadFileError) {
                if (state.action == FileAction.view) {
                  Navigator.of(context).pop();
                }
                if (state.message.isNotEmpty) {
                  showErorrToast(state.message);
                }
              }
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  showTrailingIcon: false,
                  initiallyExpanded: initiallyExpanded,
                  tilePadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                  leading: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: FaIcon(
                      FontAwesomeIcons.fileInvoiceDollar,
                      color: AppColors.orange,
                      size: 20.sp,
                    ),
                  ),
                  title: Text(
                    contractName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  trailing: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.onSurface.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20.sp,
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  children:
                      billingData
                          ?.map(
                            (e) => BlocProvider(
                              create: (_) => sl<GetFilesCubit>(),
                              child: Builder(
                                builder: (context) {
                                  return Container(
                                    margin: EdgeInsets.only(top: 8.h),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.05,
                                        ),
                                      ),
                                    ),
                                    child: ExpansionTile(
                                      tilePadding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 4.h,
                                      ),
                                      onExpansionChanged: (expanded) {
                                        if (expanded) {
                                          context
                                              .read<GetFilesCubit>()
                                              .getFiles(
                                                ClientFileParams(
                                                  id: e.historyId.toInt(),
                                                  type: ClientFileType.billing,
                                                ),
                                              );
                                        }
                                      },
                                      leading: Container(
                                        padding: EdgeInsets.all(6.w),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: FaIcon(
                                          FontAwesomeIcons.calendarDay,
                                          color: colorScheme.primary,
                                          size: 14.sp,
                                        ),
                                      ),
                                      title: Text(
                                        DateFormat(
                                          'dd MMMM yyyy',
                                        ).format(e.historyDate),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                      childrenPadding: EdgeInsets.only(
                                        bottom: 8.h,
                                        left: 8.w,
                                        right: 8.w,
                                      ),
                                      expandedCrossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        BlocBuilder<
                                          GetFilesCubit,
                                          GetFilesState
                                        >(
                                          builder: (context, state) {
                                            if (state is GetFilesLoading) {
                                              return const Center(
                                                child: Padding(
                                                  padding: EdgeInsets.all(8.0),
                                                  child:
                                                      CircularProgressIndicator.adaptive(
                                                        strokeWidth: 2,
                                                      ),
                                                ),
                                              );
                                            } else if (state is GetFilesError) {
                                              return Padding(
                                                padding: const EdgeInsets.all(
                                                  8.0,
                                                ),
                                                child: Text(
                                                  state.message,
                                                  style: TextStyle(
                                                    color: colorScheme.error,
                                                    fontSize: 12.sp,
                                                  ),
                                                ),
                                              );
                                            } else if (state
                                                is GetFilesSuccess) {
                                              if (state.files.isEmpty) {
                                                return Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Text(
                                                    LocaleKeys
                                                        .no_files_or_folders
                                                        .tr(),
                                                    style: TextStyle(
                                                      color: colorScheme
                                                          .onSurface
                                                          .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                      fontSize: 12.sp,
                                                    ),
                                                  ),
                                                );
                                              }
                                              return Column(
                                                children:
                                                    state.files
                                                        .map(
                                                          (
                                                            file,
                                                          ) => BillingFileTile(
                                                            fileName:
                                                                file.originalName,
                                                            fileType:
                                                                file.fileType,
                                                            onView: () {
                                                              final token =
                                                                  sl<LoginInfoCubit>()
                                                                      .user!
                                                                      .clientUser!
                                                                      .customerAccessToken;
                                                              context
                                                                  .read<
                                                                    ReadFileCubit
                                                                  >()
                                                                  .readClientFile(
                                                                    ReadClientFileParams(
                                                                      id:
                                                                          file.fileId,
                                                                      type:
                                                                          FileAction
                                                                              .view,
                                                                      xT: token,
                                                                    ),
                                                                  );
                                                            },
                                                            onDownload: () {
                                                              final token =
                                                                  sl<LoginInfoCubit>()
                                                                      .user!
                                                                      .clientUser!
                                                                      .customerAccessToken;
                                                              context
                                                                  .read<
                                                                    ReadFileCubit
                                                                  >()
                                                                  .readClientFile(
                                                                    ReadClientFileParams(
                                                                      id:
                                                                          file.fileId,
                                                                      type:
                                                                          FileAction
                                                                              .download,
                                                                      xT: token,
                                                                    ),
                                                                  );
                                                            },
                                                          ),
                                                        )
                                                        .toList(),
                                              );
                                            }
                                            return const SizedBox.shrink();
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          )
                          .toList() ??
                      [],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
