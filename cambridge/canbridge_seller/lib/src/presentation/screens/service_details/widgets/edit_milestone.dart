import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/heading.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';

class EditMilestoneDialog extends StatefulWidget {
  EditMilestoneDialog(
      {super.key, required this.description, required this.title});

  String title;
  String description;

  @override
  State<EditMilestoneDialog> createState() => _EditMilestoneDialogState();
}

const List<String> proofs = <String>[
  'Location',
  'Image',
  'Text',
];

class _EditMilestoneDialogState extends State<EditMilestoneDialog> {
  final TextEditingController titleController = TextEditingController();

  final TextEditingController descriptionController = TextEditingController();
  String proof = proofs.first;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    titleController.text = widget.title;
    descriptionController.text = widget.description;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: constants.responsivePadding20),
              child: HeadingWidget(
                title: "Edit Milestone",
                color: ColorConstants().secondaryColor,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            TextFieldWidget(
              hintText: "Title",
              controller: titleController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 1,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
              isEnabled: true,
              filledColor: ColorConstants().thirdColor,
            ),
            const SizedBox(
              height: 10,
            ),
            TextFieldWidget(
              hintText: "Description",
              controller: descriptionController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 5,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
              isEnabled: true,
              filledColor: ColorConstants().thirdColor,
            ),
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Proof",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: constants.responsiveFontSize14),
                  ),
                  DropdownButton<String>(
                    value: proof,
                    icon: null,
                    elevation: 16,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.red),
                    underline: null,
                    onChanged: (String? value) {
                      setState(() {
                        proof = value!;
                      });
                    },
                    items: proofs.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              function: () async {
                FocusScope.of(context).unfocus();
              },
              text: 'Save',
              fontSize: constants.responsiveFontSize20,
              padding: constants.responsivePadding15,
              hasShadow: false,
              isFilled: true,
              buttonColor: ColorConstants().primaryColor,
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}
