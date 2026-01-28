import 'dart:io';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart' as picker;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/enums/client_file_type.dart';
import 'package:tadween/core/enums/file_action.dart';
import 'package:tadween/core/enums/file_type.dart' as app;
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/billing/data/models/billing_response.dart';
import 'package:tadween/features/billing/data/repositories/billing_repository.dart';
import 'package:tadween/features/billing/presentation/cubit/get_files/get_files_cubit.dart';
import 'package:tadween/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:tadween/features/billing/presentation/pages/pdf_screen.dart';
import 'package:tadween/features/billing/presentation/widgets/billing_file_tile.dart';
import 'package:tadween/features/document/presentation/widgets/generic_file_viewer_dialog.dart';
import 'package:tadween/injection_container.dart';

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
        showErorrToast("File not found");
        return;
      }
      // Read raw bytes of the file
      final Uint8List bytes = await tempFile.readAsBytes();
      // Determine file type for picker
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

      // Save file with bytes (correct way on Android & iOS)
      String? outputPath = await picker.FilePicker.platform.saveFile(
        dialogTitle: 'Save File',
        fileName: fileName,
        bytes: bytes, // 🔥 REQUIRED ON MOBILE
        type: pickerType,
        allowedExtensions: allowedExtensions,
      );

      if (outputPath == null) {
        showErorrToast("Download cancelled");
        return;
      }
      showSucessToast("Saved: ${outputPath.split('/').last}");
    } catch (e) {
      showErorrToast("Failed to save file: $e");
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
                  // Show loading dialog for view action
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                  );
                } else if (state.action == FileAction.download) {
                  showSucessToast("Downloading file...");
                }
              } else if (state is ReadFileSuccess) {
                if (state.action == FileAction.view) {
                  Navigator.of(context).pop(); // Close loading dialog
                  // Check file type and show appropriate viewer
                  if (state.data.fileType == app.FileType.pdf) {
                    // Navigate to PDF screen
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => PDFScreen(
                              localPath: state.data.filePath,
                              title: state.data.fileName ?? 'PDF Document',
                            ),
                      ),
                    );
                  } else {
                    // Show generic file viewer dialog
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder:
                          (_) => GenericFileViewerDialog(
                            filePath: state.data.filePath,
                            fileName: state.data.fileName ?? 'File',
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
                  Navigator.of(context).pop(); // Close loading dialog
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
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  showTrailingIcon: true,
                  initiallyExpanded: initiallyExpanded,
                  expandedAlignment: Alignment.topRight,
                  tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                  childrenPadding: EdgeInsets.symmetric(horizontal: 12.w),
                  title: Text(contractName, style: TextStyles.bold16),
                  children:
                      billingData
                          ?.map(
                            (e) => BlocProvider(
                              create: (_) => sl<GetFilesCubit>(),
                              child: Builder(
                                builder: (context) {
                                  return ExpansionTile(
                                    tilePadding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                    ),
                                    onExpansionChanged: (expanded) {
                                      if (expanded) {
                                        context.read<GetFilesCubit>().getFiles(
                                          ClientFileParams(
                                            id: e.historyId.toInt(),
                                            type: ClientFileType.billing,
                                          ),
                                        );
                                      }
                                    },
                                    title: Row(
                                      spacing: 4,
                                      children: [
                                        Icon(
                                          FontAwesomeIcons.solidCalendarDays,
                                          color: AppColors.greyLight,
                                          size: 18.sp,
                                        ),
                                        Text(
                                          DateFormat(
                                            'dd MMMM yyyy',
                                          ).format(e.historyDate),
                                          style: TextStyles.regular14,
                                        ),
                                      ],
                                    ),
                                    childrenPadding: EdgeInsets.zero,
                                    expandedCrossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      BlocBuilder<GetFilesCubit, GetFilesState>(
                                        builder: (context, state) {
                                          if (state is GetFilesLoading) {
                                            return const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            );
                                          } else if (state is GetFilesError) {
                                            return Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(
                                                state.message,
                                                style: TextStyle(
                                                  color: colorScheme.error,
                                                ),
                                              ),
                                            );
                                          } else if (state is GetFilesSuccess) {
                                            if (state.files.isEmpty) {
                                              return Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Text(
                                                  "No files found",
                                                  style: TextStyles.regular14
                                                      .copyWith(
                                                        color:
                                                            AppColors.greyLight,
                                                      ),
                                                ),
                                              );
                                            }
                                            // Build a list of BillingFileTile widgets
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
