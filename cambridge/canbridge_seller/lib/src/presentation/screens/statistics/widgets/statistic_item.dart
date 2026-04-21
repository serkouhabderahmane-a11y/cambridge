import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class StatisticItemWidget extends StatelessWidget {
  StatisticItemWidget({super.key, required this.text, required this.count});

  String text;
  String count;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
                fontSize: constants.responsiveFontSize14,
                fontWeight: FontWeight.w600),
          ),
          Container(
            padding: EdgeInsets.only(
                left: constants.responsivePadding10,
                right: constants.responsivePadding10,
                top: constants.responsivePadding5,
                bottom: constants.responsivePadding5),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: ColorConstants().secondaryColor.withOpacity(0.1)),
            child: Text(
              count,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: constants.responsiveFontSize14),
            ),
          )
        ],
      ),
    );
  }
}
