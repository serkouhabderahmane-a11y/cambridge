import 'package:flutter/material.dart';

import '../../../../../main.dart';

class VerificationItemWidget extends StatelessWidget {
  VerificationItemWidget(
      {super.key,
      required this.text,
      required this.buttonColor,
      required this.buttonText,
      required this.buttonFontColor});

  String text;
  String buttonText;
  Color buttonColor;
  Color buttonFontColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          top: constants.responsivePadding5,
          bottom: constants.responsivePadding5),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: constants.responsiveFontSize14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Container(
            width: MediaQuery.of(context).size.width * 0.25,
            padding: EdgeInsets.only(
              top: constants.responsivePadding5,
              bottom: constants.responsivePadding5,
            ),
            decoration: BoxDecoration(
                color: buttonColor, borderRadius: BorderRadius.circular(15)),
            alignment: Alignment.center,
            child: Text(
              buttonText,
              style: TextStyle(
                  color: buttonFontColor,
                  fontWeight: FontWeight.w500,
                  fontSize: constants.responsiveFontSize14),
            ),
          )
        ],
      ),
    );
  }
}
