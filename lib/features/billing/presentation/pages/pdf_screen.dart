import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class PDFScreen extends StatefulWidget {
  final String? fileUrl;
  final String? localPath;
  final String title;

  const PDFScreen({
    super.key,
    this.fileUrl,
    this.localPath,
    required this.title,
  }) : assert(
         fileUrl != null || localPath != null,
         'Either fileUrl or localPath must be provided',
       );

  @override
  State<PDFScreen> createState() => _PDFScreenState();
}

class _PDFScreenState extends State<PDFScreen> {
  String? localFilePath;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    if (widget.localPath != null) {
      // If local path is provided, use it directly
      localFilePath = widget.localPath;
    } else {
      // Otherwise download from URL
      _downloadPDF();
    }
  }

  Future<void> _downloadPDF() async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.pdf';
      final dio = sl<Dio>();

      final response = await dio.download(
        widget.fileUrl!,
        filePath,
        onReceiveProgress: (count, total) {
          // ممكن تضيف progress bar هنا لو حبيت
        },
      );

      if (response.statusCode == 200 && File(filePath).existsSync()) {
        setState(() => localFilePath = filePath);
      } else {
        log("Failed to download PDF: ${response.statusCode}");
        setState(() => _isError = true);
      }
    } catch (e) {
      log("Error downloading PDF: $e");
      setState(() => _isError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_isError) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(LocaleKeys.failed_to_load_pdf.tr()),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _downloadPDF,
              child: Text(LocaleKeys.retry.tr()),
            ),
          ],
        ),
      );
    } else if (localFilePath == null) {
      body = const Center(child: SpinnerLoading());
    } else {
      body = PDFView(
        filePath: localFilePath,
        autoSpacing: false,
        swipeHorizontal: false,
        pageFling: true,
        onError: (dynamic error) => log('PDF error: $error'),
        onPageError:
            (int? page, dynamic error) => log('Page $page error: $error'),
      );
    }

    return Scaffold(appBar: AppBar(title: Text(widget.title)), body: body);
  }
}
