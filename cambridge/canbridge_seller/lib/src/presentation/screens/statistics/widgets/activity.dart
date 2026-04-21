import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';

class ActivityWidget extends StatelessWidget {
  ActivityWidget({super.key, required this.title});

  String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(constants.responsivePadding20),
      margin: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20,
          top: constants.responsivePadding10,
          bottom: constants.responsivePadding10),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                "200\$",
                style: TextStyle(
                    color: ColorConstants().fifthColor,
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/svgs/provider_icon.svg",
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        "Order ID",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontSize: constants.responsiveFontSize14,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "12345",
                    style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontSize: constants.responsiveFontSize14,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/svgs/calender_icon.svg",
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        "Completed Date",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontSize: constants.responsiveFontSize14,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "15-Oct-2024",
                    style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontSize: constants.responsiveFontSize14,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/svgs/provider_icon.svg",
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        "Provider",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontSize: constants.responsiveFontSize14,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "ED Solution",
                    style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontSize: constants.responsiveFontSize14,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              TextButtonWidget(
                buttonWidth: MediaQuery.of(context).size.width * 0.25,
                function: () {},
                text: 'See Details',
                fontSize: constants.responsiveFontSize14,
                padding: constants.responsivePadding10,
                hasShadow: false,
                isFilled: false,
                buttonColor: ColorConstants().primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
