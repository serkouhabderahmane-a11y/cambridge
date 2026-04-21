import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';

class EmailOtpVerificationWidget extends StatelessWidget {
  const EmailOtpVerificationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants().secondaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Enter Email OTP ",
            style: TextStyle(
                color: ColorConstants().primaryColor,
                fontWeight: FontWeight.w700,
                fontSize: constants.responsiveFontSize18),
          ),
          Text(
            "Check Your Email!",
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: constants.responsiveFontSize14),
          ),
          Text(
            "A confirmation link has been sent to your email. Please click the link to verify your account. If you don't see it, check your spam or junk folder.",
            style: TextStyle(fontSize: constants.responsiveFontSize12),
          ),
          const SizedBox(
            height: 20,
          ),
          OtpTextField(
              mainAxisAlignment: MainAxisAlignment.center,
              numberOfFields: 5,
              fillColor: Colors.black.withOpacity(0.1),
              filled: true,
              onSubmit: (code) => print("OTP is => $code")),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.3,
                function: () {
                  FocusScope.of(context).unfocus();
                },
                text: 'Confirm Code',
                fontSize: constants.responsiveFontSize14,
                padding: constants.responsivePadding5,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().primaryColor,
              ),
              TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.3,
                function: () {
                  FocusScope.of(context).unfocus();
                },
                text: 'Reset Code',
                fontSize: constants.responsiveFontSize14,
                padding: constants.responsivePadding5,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
