import 'dart:developer';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/features/document/presentation/dialogs/dialogs_barrel.dart';
import 'package:tadween/injection_container.dart';
import 'package:tadween/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:tadween/features/document/data/params/read_document_file_params.dart';
import 'package:tadween/core/enums/file_action.dart';
import 'package:tadween/features/billing/presentation/pages/pdf_screen.dart';
import 'package:tadween/core/enums/file_type.dart';
import 'package:tadween/features/manual_reports/presentation/widgets/manual_reports_widgets_barrel.dart';
import 'package:tadween/features/document/presentation/widgets/document_widgets_barrel.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  bool _isFoldersPanelExpanded = true;
  int? _selectedContractId;
  final ScrollController _contractsScrollController = ScrollController();
  DocumentFoldersLoaded? _lastLoadedState;

  @override
  void dispose() {
    _contractsScrollController.dispose();
    super.dispose();
  }

  void _selectContract(int contractId) {
    if (_selectedContractId != contractId) {
      setState(() {
        _selectedContractId = contractId;
      });
      context.read<DocumentCubit>().initialize(contractId);
    }
  }

  void _showContractsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (modalContext) => ContractsBottomSheet(
            parentContext: context,
            selectedContractId: _selectedContractId,
            onContractSelected: _selectContract,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return BlocProvider(
      create: (_) => sl<ContractsCubit>(),
      child: Builder(
        builder: (context) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              final contractsCubit = context.read<ContractsCubit>();
              if (contractsCubit.state.contracts.isEmpty) {
                contractsCubit.initScroll();
                contractsCubit.getContractsFirstTime();
              }
            }
          });

          return BlocListener<ContractsCubit, ContractsState>(
            listener: (context, state) {
              if (state.contracts.isNotEmpty && _selectedContractId == null) {
                setState(() {
                  _selectedContractId = state.contracts.first.contractId;
                });
                context.read<DocumentCubit>().initialize(_selectedContractId!);
              }
            },
            child: Scaffold(
              drawer:
                  isMobile
                      ? DocumentDrawer(
                        onUpload:
                            () => _pickAndUploadFile(context, toRoot: true),
                        onCreateFolder: () => _showCreateFolderDialog(context),
                        onDeleteFolder:
                            (folder) =>
                                _showDeleteFolderDialog(context, folder),
                        onRenameFolder:
                            (folder) =>
                                _showRenameFolderDialog(context, folder),
                        onFolderDrop: (droppedFolder, targetFolder) {
                          if (droppedFolder.folderId != targetFolder.folderId) {
                            context.read<DocumentCubit>().moveFolder(
                              folderId: droppedFolder.folderId.toInt(),
                              targetParentId: targetFolder.folderId.toInt(),
                            );
                          }
                        },
                        onFileDrop: (droppedFile, targetFolder) {
                          context.read<DocumentCubit>().moveFile(
                            fileId: droppedFile.fileId,
                            targetFolderId: targetFolder.folderId.toInt(),
                          );
                        },
                        isReadOnly:
                            (folder) =>
                                folder.folderName.toLowerCase() == 'reports',
                        onCreateSubfolder:
                            (folder) =>
                                _showCreateSubfolderDialog(context, folder),
                      )
                      : null,
              appBar: AppBar(
                title: Text(
                  LocaleKeys.documents.tr(),
                  style: TextStyles.bold20,
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<DocumentCubit>().loadAllFolders();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: Column(
                children: [
                  ContractSelectorWidget(
                    selectedContractId: _selectedContractId,
                    onTap: () => _showContractsBottomSheet(context),
                  ),
                  BlocBuilder<DocumentCubit, DocumentState>(
                    builder: (context, state) {
                      if (state is DocumentUploading) {
                        return UploadProgressBanner(state: state);
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  Expanded(
                    child: BlocConsumer<DocumentCubit, DocumentState>(
                      listener: (context, state) {
                        if (!mounted) return;
                        if (state is DocumentError) {
                          showErorrToast(state.message);
                        } else if (state is DocumentUploadSuccess) {
                          showSucessToast(
                            "${state.fileName} ${LocaleKeys.upload_success.tr()}",
                          );
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              context.read<DocumentCubit>().clearUploadState();
                            }
                          });
                        } else if (state is DocumentUploadError) {
                          if (mounted) {
                            showErorrToast(state.message);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                context
                                    .read<DocumentCubit>()
                                    .clearUploadState();
                              }
                            });
                          }
                        }
                        if (state is DocumentFoldersLoaded) {
                          _lastLoadedState = state;
                        }
                      },
                      builder: (context, state) {
                        if (state is DocumentLoading) {
                          return const Center(child: SpinnerLoading());
                        }
                        if (state is DocumentError) {
                          final theme = Theme.of(context);
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64.sp,
                                  color: theme.colorScheme.error,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  state.message,
                                  style: TextStyles.regular16,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 16.h),
                                ElevatedButton(
                                  onPressed: () {
                                    context
                                        .read<DocumentCubit>()
                                        .loadAllFolders();
                                  },
                                  child: Text(LocaleKeys.retry.tr()),
                                ),
                              ],
                            ),
                          );
                        }

                        final contentState =
                            state is DocumentFoldersLoaded
                                ? state
                                : (state is DocumentUploading &&
                                        _lastLoadedState != null
                                    ? _lastLoadedState!
                                    : null);

                        if (contentState != null) {
                          return _buildContent(context, contentState, isMobile);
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
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    DocumentFoldersLoaded state,
    bool isMobile,
  ) {
    if (isMobile) {
      return Column(
        children: [
          DocumentFilesHeaderWidget(
            selectedFolder: state.selectedFolder,
            allFolders: state.folders,
            subfoldersCount: state.currentFolderSubfolders.length,
            filesCount: state.currentFolderFiles.length,
            onUpload: () => _pickAndUploadFile(context),
          ),
          Expanded(
            child: DocumentFilesListWidget(
              subfolders: state.currentFolderSubfolders,
              files: state.currentFolderFiles,
              allFolders: state.folders,
              onFileTap: (file) => _handleFileTap(context, file),
              onShowDeleteFolderDialog:
                  (folder) => _showDeleteFolderDialog(context, folder),
              onShowRenameFolderDialog:
                  (folder) => _showRenameFolderDialog(context, folder),
              onShowCreateSubfolderDialog:
                  (folder) => _showCreateSubfolderDialog(context, folder),
              onShowRenameFileDialog:
                  (file) => _showRenameFileDialog(context, file),
              onShowDeleteFileDialog:
                  (file) => _showDeleteFileDialog(context, file),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _isFoldersPanelExpanded ? 230.w : 0,
          curve: Curves.easeInOut,
          child: ClipRect(
            child: OverflowBox(
              minWidth: 0,
              maxWidth: 230.w,
              alignment: Alignment.centerLeft,
              child: Container(
                width: 230.w,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    right: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    DocumentFoldersHeaderWidget(
                      onUpload: () => _pickAndUploadFile(context, toRoot: true),
                      onCreateFolder: () => _showCreateFolderDialog(context),
                    ),
                    Expanded(
                      child: DocumentFoldersTreeWidget(
                        folders: state.folders,
                        selectedFolder: state.selectedFolder,
                        onDelete:
                            (folder) =>
                                _showDeleteFolderDialog(context, folder),
                        onRename:
                            (folder) =>
                                _showRenameFolderDialog(context, folder),
                        onFolderDrop: (droppedFolder, targetFolder) {
                          if (droppedFolder.folderId != targetFolder.folderId) {
                            context.read<DocumentCubit>().moveFolder(
                              folderId: droppedFolder.folderId.toInt(),
                              targetParentId: targetFolder.folderId.toInt(),
                            );
                          }
                        },
                        onFileDrop: (droppedFile, targetFolder) {
                          context.read<DocumentCubit>().moveFile(
                            fileId: droppedFile.fileId,
                            targetFolderId: targetFolder.folderId.toInt(),
                          );
                        },
                        isReadOnly:
                            (folder) =>
                                folder.folderName.toLowerCase() == 'reports',
                        onCreateSubfolder:
                            (folder) =>
                                _showCreateSubfolderDialog(context, folder),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _isFoldersPanelExpanded = !_isFoldersPanelExpanded;
            });
          },
          child: Container(
            width: 20.w,
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: Container(
                width: 4.w,
                height: 32.h,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.outline.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2.r),
                ),
                child: Icon(
                  _isFoldersPanelExpanded
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  size: 12.sp,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              DocumentFilesHeaderWidget(
                selectedFolder: state.selectedFolder,
                allFolders: state.folders,
                subfoldersCount: state.currentFolderSubfolders.length,
                filesCount: state.currentFolderFiles.length,
                onUpload: () => _pickAndUploadFile(context),
              ),
              Expanded(
                child: DocumentFilesListWidget(
                  subfolders: state.currentFolderSubfolders,
                  files: state.currentFolderFiles,
                  allFolders: state.folders,
                  onFileTap: (file) => _handleFileTap(context, file),
                  onShowDeleteFolderDialog:
                      (folder) => _showDeleteFolderDialog(context, folder),
                  onShowRenameFolderDialog:
                      (folder) => _showRenameFolderDialog(context, folder),
                  onShowCreateSubfolderDialog:
                      (folder) => _showCreateSubfolderDialog(context, folder),
                  onShowRenameFileDialog:
                      (file) => _showRenameFileDialog(context, file),
                  onShowDeleteFileDialog:
                      (file) => _showDeleteFileDialog(context, file),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleFileTap(BuildContext context, FileData file) {
    final readFileCubit = sl<ReadFileCubit>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => BlocProvider.value(
            value: readFileCubit,
            child: BlocConsumer<ReadFileCubit, ReadFileState>(
              listener: (context, state) {
                if (state is ReadFileSuccess) {
                  Navigator.of(dialogContext).pop();
                  if (state.data.fileType == FileType.img) {
                    showDialog(
                      context: dialogContext,
                      builder:
                          (ctx) => ImagePreviewDialog(
                            fileName: state.data.originalName ?? 'Image',
                            filePath: state.data.filePath,
                          ),
                    );
                  } else if (state.data.fileType == FileType.pdf) {
                    Navigator.of(dialogContext).push(
                      MaterialPageRoute(
                        builder:
                            (ctx) => PDFScreen(
                              localPath: state.data.filePath,
                              title: state.data.originalName ?? 'PDF Document',
                            ),
                      ),
                    );
                  } else {
                    showDialog(
                      context: dialogContext,
                      builder:
                          (ctx) => GenericFileViewerDialog(
                            filePath: state.data.filePath,
                            fileName:
                                state.data.originalName ??
                                state.data.fileName ??
                                'File',
                            fileType: state.data.fileType,
                          ),
                    );
                  }
                } else if (state is ReadFileError) {
                  Navigator.of(dialogContext).pop();
                  showErorrToast(state.message);
                }
              },
              builder: (context, state) {
                return Dialog(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SpinnerLoading(),
                        SizedBox(height: 16.h),
                        Text(
                          LocaleKeys.loading.tr(),
                          style: TextStyles.regular16,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
    );
    readFileCubit.readDocumentFile(
      ReadDocumentFileParams(
        fileId: file.fileId,
        type: FileAction.view,
        originalFileName: file.originalName,
      ),
    );
  }

  Future<void> _pickAndUploadFile(
    BuildContext context, {
    bool toRoot = false,
  }) async {
    final cubit = context.read<DocumentCubit>();
    final state = cubit.state;
    try {
      final result = await file_picker.FilePicker.platform.pickFiles(
        type: file_picker.FileType.any,
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null && mounted) {
        final file = File(result.files.single.path!);
        int? folderId;
        if (toRoot) {
          folderId = null;
        } else if (state is DocumentFoldersLoaded &&
            state.selectedFolder != null) {
          folderId = state.selectedFolder!.folderId.toInt();
        } else {
          folderId = null;
        }
        await cubit.uploadFile(file: file, folderId: folderId);
      }
    } catch (e) {
      log(e.toString());
      if (mounted) {
        showErorrToast(e.toString());
      }
    }
  }

  void _showCreateFolderDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateFolderDialog(parentId: null),
    );
  }

  void _showCreateSubfolderDialog(
    BuildContext context,
    FolderData parentFolder,
  ) {
    showDialog(
      context: context,
      builder:
          (context) =>
              CreateFolderDialog(parentId: parentFolder.folderId.toInt()),
    );
  }

  void _showRenameFolderDialog(BuildContext context, FolderData folder) {
    showDialog(
      context: context,
      builder: (context) => RenameFolderDialog(folder: folder),
    );
  }

  void _showDeleteFolderDialog(BuildContext context, FolderData folder) {
    showDialog(
      context: context,
      builder: (context) => DeleteFolderDialog(folder: folder),
    );
  }

  void _showRenameFileDialog(BuildContext context, FileData file) {
    showDialog(
      context: context,
      builder: (context) => RenameFileDialog(file: file),
    );
  }

  void _showDeleteFileDialog(BuildContext context, FileData file) {
    showDialog(
      context: context,
      builder: (context) => DeleteFileDialog(file: file),
    );
  }
}
