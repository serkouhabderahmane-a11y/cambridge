import 'package:flutter/material.dart';

import '../../../main.dart';

class HeadingWidget extends StatelessWidget {
  HeadingWidget({super.key, required this.title, required this.color});

  String title;
  Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20),
      child: Text(
        title,
        style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: constants.responsiveFontSize20,
            color: color),
      ),
    );
  }
}
