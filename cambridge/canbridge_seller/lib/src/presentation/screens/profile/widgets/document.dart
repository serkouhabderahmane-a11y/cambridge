import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart';

import '/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

import '../../../../../main.dart';
import '../../../widgets/heading.dart';

class DocumentWidget extends StatefulWidget {
  final String? expDate;
  final String title;
  final String? imgUrl;

  const DocumentWidget({
    super.key,
    required this.title,
    required this.imgUrl,
    required this.expDate,
  });

  @override
  State<DocumentWidget> createState() => _DocumentWidgetState();
}

class _DocumentWidgetState extends State<DocumentWidget> {
  File? selectedFile;
  String? fileName;

  bool isImage(String path) {
    final ext = path.toLowerCase();
    return ext.endsWith(".jpg") ||
        ext.endsWith(".jpeg") ||
        ext.endsWith(".png");
  }

  bool isPdf(String path) => path.toLowerCase().endsWith(".pdf");

  @override
  Widget build(BuildContext context) {
    final previewWidget = _buildPreview();

    return Card(
      margin: EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Section
            Text(
              widget.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: ColorConstants().primaryColor,
              ),
            ),
            SizedBox(height: 8),

            // Expiration Date Section
            ExpirationDateWidget(expDate: widget.expDate),
            SizedBox(height: 16),

            // File Preview Section
            GestureDetector(
              onTap: pickFile,
              child: previewWidget,
            ),
          ],
        ),
      ),
    );
  }

  /// ----------------------------------------------------------
  /// PREVIEW BUILDER
  /// ----------------------------------------------------------
  Widget _buildPreview() {
    final file = selectedFile;
    final hasSelected = file != null;

    if (hasSelected) {
      final path = file!.path;

      return _buildPreviewBox(
        child: isImage(path)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  file,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            : isPdf(path)
                ? _buildPdfPreview(basename(path))
                : _buildFilePreview(basename(path)),
        label: basename(path),
      );
    }

    if ((widget.imgUrl ?? "").isNotEmpty) {
      final url = widget.imgUrl!;

      return _buildPreviewBox(
        child: isImage(url)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  url,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      _buildFilePreview("File preview not available"),
                ),
              )
            : _buildFilePreview("Preview not available"),
        label: basename(url),
      );
    }

    return _buildPreviewBox(
      child: _buildFilePreview("No document selected"),
      label: "",
    );
  }

  /// ----------------------------------------------------------
  /// PREVIEW BOX
  /// ----------------------------------------------------------
  Widget _buildPreviewBox({required Widget child, required String label}) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: ColorConstants().backgroundcolor,
        border:
            Border.all(color: ColorConstants().borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          child,
          if (label.isNotEmpty) ...[
            SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: ColorConstants().secondaryColor,
              ),
            ),
          ]
        ],
      ),
    );
  }

  /// ----------------------------------------------------------
  /// FILE ICON PREVIEW
  /// ----------------------------------------------------------
  Widget _buildFilePreview(String title) {
    return Column(
      children: [
        Icon(Icons.insert_drive_file_rounded,
            size: 40, color: ColorConstants().secondaryColor),
        SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: ColorConstants().secondaryColor,
          ),
        ),
      ],
    );
  }

  /// ----------------------------------------------------------
  /// PDF PREVIEW
  /// ----------------------------------------------------------
  Widget _buildPdfPreview(String fileName) {
    return Column(
      children: [
        Icon(Icons.picture_as_pdf_rounded, size: 40, color: Colors.redAccent),
        SizedBox(height: 10),
        Text(
          fileName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: ColorConstants().secondaryColor,
          ),
        ),
      ],
    );
  }

  /// ----------------------------------------------------------
  /// PICK FILE
  /// ----------------------------------------------------------
  Future<void> pickFile() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.any);

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        fileName = basename(selectedFile!.path);
      });
    }
  }
}

class ExpirationDateWidget extends StatefulWidget {
  const ExpirationDateWidget({
    super.key,
    required this.expDate,
  });

  final String? expDate;

  @override
  _ExpirationDateWidgetState createState() => _ExpirationDateWidgetState();
}

class _ExpirationDateWidgetState extends State<ExpirationDateWidget> {
  String? pickedDate;

  @override
  void initState() {
    super.initState();
    pickedDate = widget.expDate ?? null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: ColorConstants().backgroundcolor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 10,
            color: ColorConstants().secondaryColor.withOpacity(0.1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Expiration Date",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: ColorConstants().primaryColor,
            ),
          ),
          GestureDetector(
            onTap: () async {
              DateTime? selectedDate = await showDatePicker(
                context: context,
                initialDate: pickedDate == null
                    ? DateTime.now()
                    : DateTime.parse(pickedDate!),
                firstDate: DateTime(2020),
                lastDate: DateTime(2101),
              );
              if (selectedDate != null) {
                setState(() {
                  pickedDate = "${selectedDate.toLocal()}".split(' ')[0];
                });
              }
            },
            child: Text(
              "Pick Expiration Date",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: ColorConstants().primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
