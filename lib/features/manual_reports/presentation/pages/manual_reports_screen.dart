import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';
import 'package:tadween/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:tadween/features/document/data/params/read_document_file_params.dart';
import 'package:tadween/core/enums/file_action.dart';
import 'package:tadween/features/billing/presentation/pages/pdf_screen.dart';
import 'package:tadween/core/enums/file_type.dart';
import 'package:tadween/features/document/presentation/widgets/image_preview_dialog.dart';
import 'package:tadween/features/document/presentation/widgets/generic_file_viewer_dialog.dart';
import 'package:tadween/features/manual_reports/presentation/widgets/manual_reports_widgets_barrel.dart';

class ManualReportsScreen extends StatefulWidget {
  const ManualReportsScreen({super.key});

  @override
  State<ManualReportsScreen> createState() => _ManualReportsScreenState();
}

class _ManualReportsScreenState extends State<ManualReportsScreen> {
  bool _isFoldersPanelExpanded = true;
  int? _selectedContractId;
  final ScrollController _contractsScrollController = ScrollController();
  DocumentFoldersLoaded? _lastLoadedState;

  @override
  void dispose() {
    _contractsScrollController.dispose();
    super.dispose();
  }

  void _selectContract(BuildContext context, int contractId) {
    if (_selectedContractId != contractId) {
      setState(() {
        _selectedContractId = contractId;
      });
      context.read<DocumentCubit>().initialize(
        contractId,
        folderName: 'Reports',
      );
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
            onContractSelected:
                (contractId) => _selectContract(context, contractId),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ContractsCubit>()),
        BlocProvider(create: (_) => sl<DocumentCubit>()),
      ],
      child: Builder(
        builder: (context) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              final contractsCubit = context.read<ContractsCubit>();

              if (contractsCubit.state.contracts.isNotEmpty) {
                if (_selectedContractId == null) {
                  setState(() {
                    _selectedContractId =
                        contractsCubit.state.contracts.first.contractId;
                  });
                  context.read<DocumentCubit>().initialize(
                    _selectedContractId!,
                    folderName: 'Reports',
                  );
                }
              } else {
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
                context.read<DocumentCubit>().initialize(
                  _selectedContractId!,
                  folderName: 'Reports',
                );
              }
            },
            child: Scaffold(
              drawer: isMobile ? const ManualReportsDrawer() : null,
              appBar: AppBar(
                title: Text(
                  LocaleKeys.manual_reports_title.tr(),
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
                  Expanded(
                    child: BlocConsumer<DocumentCubit, DocumentState>(
                      listener: (context, state) {
                        if (state is DocumentError) {
                          showErorrToast(state.message);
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
                                : _lastLoadedState;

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
          FilesHeaderWidget(
            selectedFolder: state.selectedFolder,
            allFolders: state.folders,
            subfoldersCount: state.currentFolderSubfolders.length,
            filesCount: state.currentFolderFiles.length,
          ),
          Expanded(
            child: FilesListWidget(
              subfolders: state.currentFolderSubfolders,
              files: state.currentFolderFiles,
              onFileTap: (file) => _handleFileTap(context, file),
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
                    const FoldersHeaderWidget(),
                    Expanded(
                      child: FoldersTreeWidget(
                        folders: state.folders,
                        selectedFolder: state.selectedFolder,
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
              FilesHeaderWidget(
                selectedFolder: state.selectedFolder,
                allFolders: state.folders,
                subfoldersCount: state.currentFolderSubfolders.length,
                filesCount: state.currentFolderFiles.length,
              ),
              Expanded(
                child: FilesListWidget(
                  subfolders: state.currentFolderSubfolders,
                  files: state.currentFolderFiles,
                  onFileTap: (file) => _handleFileTap(context, file),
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
                  appNavigator.pop();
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
                    appNavigator.push(
                      screen: PDFScreen(
                        localPath: state.data.filePath,
                        title: state.data.originalName ?? 'PDF Document',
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
                  appNavigator.pop();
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
}
