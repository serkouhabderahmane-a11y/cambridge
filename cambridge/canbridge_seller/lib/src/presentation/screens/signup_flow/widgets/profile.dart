import '/src/presentation/screens/signup_flow/widgets/phone_otp_verification.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import 'email_otp_verification.dart';

class ProfileWidget extends StatelessWidget {
  ProfileWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      child: Column(
        children: [
          const EmailOtpVerificationWidget(),
          const PhoneOtpVerificationWidget(),
          Container(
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
                  "Profile Image",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: constants.responsiveFontSize18),
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.only(
                              left: 20, right: 20, top: 10, bottom: 10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all()),
                          child: const Text("Upload Image"),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 20, right: 20, top: 10, bottom: 10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all()),
                          child: const Text("Preview Image"),
                        ),
                      ],
                    ),
                    ClipOval(
                      child: SizedBox.fromSize(
                        size: const Size.fromRadius(40),
                        child: Image.network(
                          'https://ui-avatars.com/api/?name=User&background=random&color=fff&size=200',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
