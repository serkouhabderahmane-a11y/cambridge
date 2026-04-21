import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class TabWidget extends StatelessWidget {
  final String text;
  final Function() onPressedFunction;
  final String tab;

  const TabWidget({
    super.key,
    required this.text,
    required this.onPressedFunction,
    required this.tab,
  });

  @override
  Widget build(BuildContext context) {
    bool isActive = text == tab;

    return GestureDetector(
      onTap: onPressedFunction,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: MediaQuery.of(context).size.width * 0.3,
        padding: EdgeInsets.symmetric(
          vertical: constants.responsivePadding10,
          horizontal: constants.responsivePadding15,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isActive ? ColorConstants().primaryColor : Colors.transparent,
          border: Border.all(
            color:
                isActive ? Colors.transparent : ColorConstants().primaryColor,
            width: 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: ColorConstants().primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                    offset: Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : ColorConstants().primaryColor,
            fontWeight: FontWeight.w600,
            fontSize: constants.responsiveFontSize14,
          ),
        ),
      ),
    );
  }
}
