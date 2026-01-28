import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class AdvancedAnalysisUploadBox extends StatefulWidget {
  final Function(PlatformFile?) onFileChanged;
  final PlatformFile? initialFile;

  const AdvancedAnalysisUploadBox({
    super.key,
    required this.onFileChanged,
    this.initialFile,
  });

  @override
  State<AdvancedAnalysisUploadBox> createState() =>
      _AdvancedAnalysisUploadBoxState();
}

class _AdvancedAnalysisUploadBoxState extends State<AdvancedAnalysisUploadBox> {
  PlatformFile? _uploadedFile;

  @override
  void initState() {
    super.initState();
    _uploadedFile = widget.initialFile;
  }

  Future<void> _pickExcelFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
        withData: true,
      );

      if (result != null) {
        setState(() {
          _uploadedFile = result.files.first;
        });
        widget.onFileChanged(_uploadedFile);
      }
    } catch (e) {
      // Handle error if needed
      debugPrint('Error picking file: $e');
    }
  }

  void _removeFile() {
    setState(() {
      _uploadedFile = null;
    });
    widget.onFileChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isDark
                ? theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                )
                : const Color(0xFFFFF9DB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isDark
                  ? theme.colorScheme.outline.withValues(alpha: 0.1)
                  : const Color(0xFFFDE68A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                LocaleKeys.reports_advanced_upload_excel.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? theme.colorScheme.primaryContainer
                          : Colors.yellow[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  LocaleKeys.reports_advanced_optional.tr(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color:
                        isDark
                            ? theme.colorScheme.onPrimaryContainer
                            : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            LocaleKeys.reports_advanced_explanation_hint.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? null : Colors.brown,
            ),
          ),
          const SizedBox(height: 12),
          if (_uploadedFile == null)
            InkWell(
              onTap: _pickExcelFile,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        isDark
                            ? theme.colorScheme.outline.withValues(alpha: 0.3)
                            : const Color(0xFFFDE68A),
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.file_upload_outlined,
                      size: 24,
                      color: isDark ? theme.colorScheme.primary : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      LocaleKeys.reports_advanced_click_upload.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _uploadedFile!.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: _removeFile,
                    icon: Icon(
                      Icons.close,
                      color: theme.colorScheme.error,
                      size: 18,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: LocaleKeys.reports_advanced_remove_file.tr(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
