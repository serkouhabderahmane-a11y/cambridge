import 'package:flutter/material.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class IconButtonWidget extends StatelessWidget {
  IconButtonWidget(
      {super.key,
      required this.icon,
      required this.onPressedFunction,
      required this.size});

  IconData icon;
  Function() onPressedFunction;
  double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        padding: EdgeInsets.all(constants.responsivePadding5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: ColorConstants().primaryColor)),
        child: Icon(
          icon,
          color: ColorConstants().primaryColor,
          size: size,
        ),
      ),
    );
  }
}
