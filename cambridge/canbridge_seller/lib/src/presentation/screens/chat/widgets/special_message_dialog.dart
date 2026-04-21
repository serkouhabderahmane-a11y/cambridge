import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';

class SpecialMessageDialog extends StatelessWidget {
  SpecialMessageDialog({
    super.key,
  });

  final TextEditingController specialMessageController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: EdgeInsets.all(constants.responsivePadding20),
              child: Text(
                "Special Message",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: constants.responsiveFontSize18),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            TextFieldWidget(
              filledColor: ColorConstants().thirdColor,
              isEnabled: true,
              hintText: "Share Your Experience",
              controller: specialMessageController,
              isPassword: false,
              validationFunction: (value) {
                return null;
              },
              textInputType: TextInputType.text,
              textFieldWidth: MediaQuery.of(context).size.width,
              onValueChange: (value) {},
              maxLines: 8,
              borderCircular: 10,
              icon: const Icon(Icons.password),
              showIcon: false,
            ),
            const SizedBox(
              height: 20,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              function: () async {
                FocusScope.of(context).unfocus();
              },
              text: 'Send',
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
