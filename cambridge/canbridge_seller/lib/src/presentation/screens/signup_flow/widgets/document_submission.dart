import 'dart:io';

import '/src/presentation/screens/signup_flow/widgets/pick_document.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';

class DocumentSubmissionWidget extends StatelessWidget {
  DocumentSubmissionWidget(
      {super.key,
      required this.certificateExpiryDate,
      required this.cvExpiryDate,
      required this.idExpiryDate,
      required this.onCertificateDateSelected,
      required this.onCvDateSelected,
      required this.onIdDateSelected,
      required this.isCertificatedDatePicked,
      required this.isCvDatePicked,
      required this.isIdDatePicked,
      required this.onIdFileSelected,
      required this.onCertificateFileSelected,
      required this.onCvFileSelected});

  DateTime cvExpiryDate;

  DateTime certificateExpiryDate;
  DateTime idExpiryDate;

  Function(DateTime) onCvDateSelected;
  Function(DateTime) onCertificateDateSelected;
  Function(DateTime) onIdDateSelected;
  bool isCvDatePicked;
  bool isCertificatedDatePicked;
  bool isIdDatePicked;
  Function(File?) onCvFileSelected;
  Function(File?) onCertificateFileSelected;
  Function(File?) onIdFileSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PickDocumentWidget(
            title: "Upload CV",
            dateTime: cvExpiryDate,
            onDateSelected: onCvDateSelected,
            isDatePicked: isCvDatePicked,
            onFileSelected: onCvFileSelected,
          ),
          SizedBox(
            height: 20,
          ),
          PickDocumentWidget(
            title: "Upload driver licence",
            dateTime: certificateExpiryDate,
            onDateSelected: onCertificateDateSelected,
            isDatePicked: isCertificatedDatePicked,
            onFileSelected: onCertificateFileSelected,
          ),
          SizedBox(
            height: 20,
          ),
          PickDateWidget(
            title: "Expiration Date",
            dateTime: certificateExpiryDate,
            onDateSelected: onCertificateDateSelected,
            isDatePicked: isCertificatedDatePicked,
            onFileSelected: onCertificateFileSelected,
          ),
          SizedBox(
            height: 20,
          ),
          PickDocumentWidget(
            title: "Upload ID",
            dateTime: idExpiryDate,
            onDateSelected: onIdDateSelected,
            isDatePicked: isIdDatePicked,
            onFileSelected: onIdFileSelected,
          ),
          SizedBox(
            height: 20,
          ),
          PickDateWidget(
            title: "Expiration Date",
            dateTime: certificateExpiryDate,
            onDateSelected: onCertificateDateSelected,
            isDatePicked: isCertificatedDatePicked,
            onFileSelected: onCertificateFileSelected,
          ),
          SizedBox(
            height: 40,
          ),
        ],
      ),
    );
  }
}
