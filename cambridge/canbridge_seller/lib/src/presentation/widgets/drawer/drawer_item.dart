import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';

class DrawerItemWidget extends StatelessWidget {
  DrawerItemWidget(
      {super.key,
      required this.iconData,
      required this.text,
      required this.isSelected,
      required this.haveCount,
      required this.count,
      required this.onPressedFunction});

  String text;
  IconData iconData;
  bool isSelected;
  bool haveCount;
  String count;
  Function() onPressedFunction;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        padding: EdgeInsets.all(constants.responsivePadding15),
        margin: EdgeInsets.only(
            top: constants.responsivePadding5,
            bottom: constants.responsivePadding5),
        decoration: BoxDecoration(
            color: isSelected
                ? ColorConstants().screenColor
                : ColorConstants().primaryColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        offset: const Offset(0, 4),
                        blurRadius: 4,
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25))
                  ]
                : []),
        child: Row(
          children: [
            Icon(
              iconData,
              color: isSelected
                  ? ColorConstants().primaryColor
                  : ColorConstants().screenColor,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              text,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: constants.responsiveFontSize13,
                  color: isSelected
                      ? ColorConstants().primaryColor
                      : ColorConstants().screenColor),
            ),
            const Spacer(),
            if (haveCount)
              Container(
                padding: EdgeInsets.only(
                    top: constants.responsivePadding5,
                    bottom: constants.responsivePadding5,
                    left: constants.responsivePadding10,
                    right: constants.responsivePadding10),
                decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConstants().primaryColor
                        : const Color(0xffFFBC99),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(
                  count,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: constants.responsiveFontSize12,
                      color: isSelected
                          ? ColorConstants().screenColor
                          : ColorConstants().secondaryColor),
                ),
              )
          ],
        ),
      ),
    );
  }
}
