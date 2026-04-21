import 'package:flutter/material.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class CardWidget extends StatelessWidget {
  CardWidget({super.key, required this.child});

  Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: constants.responsivePadding20,
        right: constants.responsivePadding20,
      ),
      padding: EdgeInsets.only(
          bottom: constants.responsivePadding20,
          top: constants.responsivePadding20),
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          color: ColorConstants().screenColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 0),
                blurRadius: 9,
                spreadRadius: 1,
                color: ColorConstants().secondaryColor.withOpacity(0.1))
          ]),
      child: child,
    );
  }
}
