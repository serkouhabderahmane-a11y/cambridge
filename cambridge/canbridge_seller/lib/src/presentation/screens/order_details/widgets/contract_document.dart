// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:canbridge_seller_clean/src/presentation/screens/service_details/widgets/edit_milestone.dart';
import 'package:flutter/material.dart';

import 'package:canbridge_seller_clean/src/data/models/order_details.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';

class ContractDocumentWidget extends StatelessWidget {
  const ContractDocumentWidget({
    super.key,
    required this.title,
    required this.proof,
    required this.isCalender,
    required this.buttonText,
    required this.onPressedFunction,
    required this.termsAndConditions,
  });
  final List<TermsAndConditions> termsAndConditions;
  final String title;
  final String? proof;
  final String buttonText;
  final Function() onPressedFunction;
  final bool isCalender;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20,
          top: constants.responsivePadding10,
          bottom: constants.responsivePadding10),
      padding: EdgeInsets.all(constants.responsivePadding20),
      decoration: BoxDecoration(
          color: ColorConstants().screenColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 0),
                blurRadius: 9,
                spreadRadius: 1,
                color: ColorConstants().secondaryColor.withOpacity(0.25))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: constants.responsiveFontSize18,
                fontWeight: FontWeight.w600,
                color: ColorConstants().primaryColor),
          ),
          const SizedBox(
            height: 20,
          ),
          Container(
            height: 120,
            decoration: proof == null
                ? BoxDecoration(
                    image: const DecorationImage(
                      image: NetworkImage(
                          "https://static.vecteezy.com/system/resources/previews/004/141/669/non_2x/no-photo-or-blank-image-icon-loading-images-or-missing-image-mark-image-not-available-or-image-coming-soon-sign-simple-nature-silhouette-in-frame-isolated-illustration-vector.jpg"),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ColorConstants().secondaryColor.withOpacity(0.2),
                    ),
                  )
                : BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(proof!),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ColorConstants().secondaryColor.withOpacity(0.2),
                    ),
                  ),
            alignment: Alignment.center,
            child: const Text(
              "",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          if (!isCalender)
            Center(
              child: TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.35,
                function: onPressedFunction,
                text: buttonText,
                fontSize: constants.responsiveFontSize14,
                padding: constants.responsivePadding15,
                hasShadow: false,
                isFilled: true,
                buttonColor: ColorConstants().primaryColor,
              ),
            ),
          if (isCalender)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Terms and conditions",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: constants.responsiveFontSize16,
                      fontWeight: FontWeight.w600),
                ),

                // RichText(
                //   text: TextSpan(
                //     children: <TextSpan>[
                //       TextSpan(
                //           text: 'Deadlines : ',
                //           style: TextStyle(
                //               fontWeight: FontWeight.bold,
                //               color: ColorConstants().secondaryColor,
                //               fontSize: constants.responsiveFontSize15)),
                //       TextSpan(
                //           text:
                //               'Display a summary of key deadlines related to the service.',
                //           style: TextStyle(
                //               color: ColorConstants().secondaryColor,
                //               fontSize: constants.responsiveFontSize15)),
                //     ],
                //   ),
                // ),
                const SizedBox(
                  height: 10,
                ),
                for (var v in termsAndConditions)
                  Column(children: [
                    RichText(
                      text: TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                              text: ' ',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstants().secondaryColor,
                                  fontSize: constants.responsiveFontSize15)),
                          TextSpan(
                              text: v.description!,
                              style: TextStyle(
                                  color: ColorConstants().secondaryColor,
                                  fontSize: constants.responsiveFontSize15)),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                  ]),
                // const SizedBox(
                //   height: 10,
                // ),
                // RichText(
                //   text: TextSpan(
                //     children: <TextSpan>[
                //       TextSpan(
                //           text: 'Shared Document : ',
                //           style: TextStyle(
                //               fontWeight: FontWeight.bold,
                //               color: ColorConstants().secondaryColor,
                //               fontSize: constants.responsiveFontSize15)),
                //       TextSpan(
                //           text:
                //               'Provide a view or download link to a shared document with additional terms or policies.',
                //           style: TextStyle(
                //               color: ColorConstants().secondaryColor,
                //               fontSize: constants.responsiveFontSize15)),
                //     ],
                //   ),
                // ),
              ],
            )
        ],
      ),
    );
  }
}
