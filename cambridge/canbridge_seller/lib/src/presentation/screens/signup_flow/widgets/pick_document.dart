import 'dart:io';

import '/src/presentation/widgets/heading.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

class PickDocumentWidget extends StatefulWidget {
  const PickDocumentWidget({
    super.key,
    required this.title,
    required this.dateTime,
    required this.onDateSelected,
    required this.isDatePicked,
    required this.onFileSelected,
  });

  final String title;
  final DateTime dateTime;
  final Function(DateTime) onDateSelected;
  final bool isDatePicked;
  final Function(File?) onFileSelected;

  @override
  State<PickDocumentWidget> createState() => _PickDocumentWidgetState();
}

class _PickDocumentWidgetState extends State<PickDocumentWidget> {
  File? selectedFile;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.dateTime;
  }

  void _pickDate() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Pick Expiration Date",
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.blueAccent),
              ),
              const SizedBox(height: 20),
              SfDateRangePicker(
                backgroundColor: Colors.white,
                selectionColor: Colors.blueAccent,
                initialSelectedDate: selectedDate,
                onSelectionChanged: (arg) {
                  if (arg.value is DateTime) {
                    setState(() => selectedDate = arg.value);
                    widget.onDateSelected(arg.value);
                    Navigator.pop(context);
                  }
                },
                selectionMode: DateRangePickerSelectionMode.single,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() => selectedFile = File(result.files.single.path!));
      widget.onFileSelected(selectedFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double boxHeight = 108;
    const double boxWidth = 168;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + Date
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.title,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            /* GestureDetector(
              onTap: _pickDate,
              child: Text(
                widget.isDatePicked
                    ? "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
                    : "Pick Expiration Date",
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Colors.blueAccent),
              ),
            ),*/
          ],
        ),
        const SizedBox(height: 10),
        // Upload Area
        selectedFile == null
            ? GestureDetector(
                onTap: () {
                  _pickFile();
                },
                child: Container(
//margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFFBDBDBD)),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(Icons.file_copy,
                          color: Colors.grey.shade400, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        "PDF,JPG,PNG",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ))
            : Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: boxWidth,
                      height: boxHeight,
                      color: Colors.grey.shade200,
                      child: selectedFile!.path.endsWith('.pdf')
                          ? pdf.PDFView(
                              filePath: selectedFile!.path,
                              enableSwipe: true,
                              swipeHorizontal: true,
                              autoSpacing: false,
                              pageFling: true,
                            )
                          : Image.file(
                              selectedFile!,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _pickFile,
                    child: Container(
                      width: boxWidth,
                      height: boxHeight,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit, color: Colors.grey.shade400),
                          const SizedBox(height: 4),
                          Text(
                            "Replace",
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}

class PickDateWidget extends StatefulWidget {
  const PickDateWidget({
    super.key,
    required this.title,
    required this.dateTime,
    required this.onDateSelected,
    required this.isDatePicked,
    required this.onFileSelected,
  });

  final String title;
  final DateTime dateTime;
  final Function(DateTime) onDateSelected;
  final bool isDatePicked;
  final Function(File?) onFileSelected;

  @override
  State<PickDateWidget> createState() => _PickDateWidgetState();
}

class _PickDateWidgetState extends State<PickDateWidget> {
  File? selectedFile;
  late DateTime selectedDate;
  bool datePicked = false;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.dateTime;
    datePicked = widget.isDatePicked;
  }

  void _pickDate() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Pick expiration Date",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 20),
              SfDateRangePicker(
                backgroundColor: Colors.white,
                selectionColor: Colors.blueAccent,
                initialSelectedDate: selectedDate,
                onSelectionChanged: (arg) {
                  if (arg.value is DateTime) {
                    setState(() {
                      selectedDate = arg.value;
                      datePicked = true;
                    });
                    widget.onDateSelected(arg.value);
                    Navigator.pop(context);
                  }
                },
                selectionMode: DateRangePickerSelectionMode.single,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double boxHeight = 108;
    const double boxWidth = 168;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + Picked Date
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Upload Area (You can add file picking logic later)
        GestureDetector(
          onTap: _pickDate,
          child: Container(
            // margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFFBDBDBD)),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.calendar_today,
                    color: Colors.grey.shade400, size: 20),
                const SizedBox(width: 6),
                Text(
                  datePicked
                      ? "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
                      : "Pick date",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
