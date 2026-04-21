import 'package:canbridge_seller_clean/src/presentation/widgets/drawer/drawer.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '/src/presentation/screens/statistics/widgets/activity.dart';
import '/src/presentation/screens/statistics/widgets/statistic_item.dart';
import '/src/presentation/widgets/card.dart';
import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';

class StatisticsScreen extends StatelessWidget {
  StatisticsScreen({super.key});

  static const routeName = "/Statistics-Screen";
  final List<SalesData> chartData = [
    SalesData(2010, 35),
    SalesData(2011, 28),
    SalesData(2012, 34),
    SalesData(2013, 32),
    SalesData(2014, 40)
  ];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Statistics";

  updateTab(String tab) {
    this.tab = tab;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        key: _scaffoldKey,
        backgroundColor: ColorConstants().screenColor,
        /*  drawer: DrawerWidget(
          tab: tab,
          updateTab: updateTab,
        ),*/
        body: SafeArea(
            child: CoverWidget(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                          onTap: () {
                            _scaffoldKey.currentState?.openDrawer();
                          },
                          child: SvgPicture.asset("assets/svgs/menu_icon.svg")),
                      HeadingWidget(
                        title: 'Dashboard',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox()
                    ],
                  ),
                ),
                HeadingWidget(
                  title: 'Statistics',
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(
                  height: 10,
                ),
                CardWidget(
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: constants.responsivePadding20,
                        right: constants.responsivePadding20),
                    child: Column(
                      children: [
                        StatisticItemWidget(
                          count: "1",
                          text: "Total Services Offered",
                        ),
                        StatisticItemWidget(
                          count: "2",
                          text: "Completed Orders",
                        ),
                        StatisticItemWidget(
                          count: "3",
                          text: "Pending Orders",
                        ),
                        StatisticItemWidget(
                          count: "4",
                          text: "Average Rating",
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                HeadingWidget(
                  title: 'Orders',
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(
                  height: 10,
                ),
                CardWidget(
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: constants.responsivePadding20,
                        right: constants.responsivePadding20),
                    child: Column(
                      children: [
                        StatisticItemWidget(
                          count: "1123",
                          text: "Paid",
                        ),
                        StatisticItemWidget(
                          count: "2908",
                          text: "In-Progress",
                        ),
                        StatisticItemWidget(
                          count: "3567",
                          text: "Own Money",
                        ),
                        StatisticItemWidget(
                          count: "4",
                          text: "Finished Reservation",
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                HeadingWidget(
                  title: 'Recent Activity',
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(
                  height: 10,
                ),
                for (int index = 0; index < 2; index++)
                  ActivityWidget(
                    title: "Visa Application Assistance",
                  ),
                const SizedBox(
                  height: 20,
                )
              ],
            ),
          ),
        )));
  }
}

class SalesData {
  SalesData(this.year, this.sales);

  final int year;
  final double sales;
}
