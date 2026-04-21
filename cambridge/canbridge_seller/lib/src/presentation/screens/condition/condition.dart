import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';

class ConditionScreen extends StatelessWidget {
  const ConditionScreen({super.key});

  static const routeName = "/Condition-Screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: ColorConstants().screenColor,
        body: CoverWidget(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(constants.responsivePadding10),
                        decoration: BoxDecoration(
                            color: ColorConstants().secondaryColor,
                            shape: BoxShape.circle),
                        child: Icon(
                          Icons.arrow_back,
                          color: ColorConstants().screenColor,
                        ),
                      ),
                    ),
                    HeadingWidget(
                      title: 'Conditions',
                      color: ColorConstants().secondaryColor,
                    ),
                    const SizedBox()
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(constants.responsivePadding20),
                margin: EdgeInsets.all(constants.responsivePadding20),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    color: ColorConstants().screenColor,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                          offset: const Offset(0, 0),
                          blurRadius: 9,
                          spreadRadius: 1,
                          color:
                              ColorConstants().secondaryColor.withOpacity(0.25))
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [],
                ),
              )
            ],
          ),
        ));
  }
}
